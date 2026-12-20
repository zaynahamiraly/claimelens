// File purpose: Collects claim details and files from the camera, photo library, or file picker.

import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/selected_document.dart';
import '../providers/claims_provider.dart';
import '../services/api_client.dart';
import 'processing_screen.dart';
import 'claim_details_screen.dart';
import 'help_screen.dart';
import '../services/workspace_service.dart';

// File transfer and server saving are different tasks; only transfer has a percentage.
enum _UploadStage { preparing, sending, savingDocuments, savingDetails }

enum _DocumentSource { camera, gallery, files }

// Defines the new claim screen used in this part of the app.
class NewClaimScreen extends StatefulWidget {
  const NewClaimScreen({super.key});
  @override
  State<NewClaimScreen> createState() => _NewClaimScreenState();
}

// Keeps the changing values and actions for this screen or widget.
class _NewClaimScreenState extends State<NewClaimScreen> {
  final documents = <SelectedDocument>[];
  final picker = ImagePicker();
  bool busy = false;
  String? error;
  final member = TextEditingController(),
      policy = TextEditingController(),
      description = TextEditingController();
  DateTime? treatmentDate;
  double? progress;
  _UploadStage uploadStage = _UploadStage.preparing;
  String? draftReference;
  final requestKey =
      List.generate(32, (_) => Random.secure().nextInt(16).toRadixString(16))
          .join();
  // Release controllers, timers, or listeners owned by this screen when it closes.
  @override
  void dispose() {
    member.dispose();
    policy.dispose();
    description.dispose();
    super.dispose();
  }

  // Match the filename extension to an allowed document content type.
  String _mime(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.docx')) {
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    }
    if (lower.endsWith('.png')) return 'image/png';
    return 'image/jpeg';
  }

  // Let the user select supported documents from the phone's files.
  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'png', 'jpg', 'jpeg'],
    );
    if (result == null) return;
    if (!mounted) return;
    setState(() {
      for (final file in result.files) {
        if (file.bytes != null) {
          documents.add(
            SelectedDocument(
              name: file.name,
              mimeType: _mime(file.name),
              bytes: file.bytes!,
            ),
          );
        }
      }
    });
  }

  // Read camera or library images and prepare them as uploadable documents.
  Future<void> _pickImages(ImageSource source) async {
    final List<XFile> images;
    if (source == ImageSource.gallery) {
      images = await picker.pickMultiImage(
          imageQuality: 90, maxWidth: 2500, maxHeight: 2500);
    } else {
      final image = await picker.pickImage(
          source: source, imageQuality: 90, maxWidth: 2500, maxHeight: 2500);
      images = image == null ? [] : [image];
    }
    final selected = <SelectedDocument>[];
    for (final image in images) {
      selected.add(
        SelectedDocument(
          name: image.name,
          mimeType: _mime(image.name),
          bytes: await image.readAsBytes(),
        ),
      );
    }
    if (mounted) setState(() => documents.addAll(selected));
  }

  // Offer all document sources in one short menu instead of filling the page with buttons.
  Future<void> _addDocuments() async {
    final source = await showModalBottomSheet<_DocumentSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a photo'),
                onTap: () => Navigator.pop(context, _DocumentSource.camera)),
            ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose photos'),
                onTap: () => Navigator.pop(context, _DocumentSource.gallery)),
            ListTile(
                leading: const Icon(Icons.attach_file),
                title: const Text('Choose files'),
                subtitle: const Text('PDF, Word or images'),
                onTap: () => Navigator.pop(context, _DocumentSource.files)),
          ]),
        ),
      ),
    );
    if (!mounted || source == null) return;
    switch (source) {
      case _DocumentSource.camera:
        await _pickImages(ImageSource.camera);
      case _DocumentSource.gallery:
        await _pickImages(ImageSource.gallery);
      case _DocumentSource.files:
        await _pickFiles();
    }
  }

  // Validate the form, upload a draft, and optionally open OCR processing.
  Future<void> _submit({bool extract = true}) async {
    // Check the file count and size before sending anything to the server.
    if (documents.isEmpty) {
      setState(() => error = 'Add at least one claim document.');
      return;
    }
    if (documents.length > 10) {
      setState(() => error = 'A claim can contain up to 10 documents.');
      return;
    }
    final oversized = documents
        .where((document) => document.bytes.length > 10 * 1024 * 1024)
        .toList();
    if (oversized.isNotEmpty) {
      setState(() => error = '${oversized.first.name} is larger than 10 MB.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
      progress = null;
      uploadStage = draftReference == null
          ? _UploadStage.preparing
          : _UploadStage.savingDetails;
    });
    try {
      final service = context.read<ClaimsProvider>().service;
      final api = workspaceApi(context);
      if (draftReference == null) {
        // Keep the draft reference so a later retry can reuse this upload.
        final claim = await service.create(documents, requestKey: requestKey,
            onSendProgress: (sent, total) {
          if (mounted) {
            setState(() {
              // Sending all bytes does not mean the server has finished saving.
              progress = total > 0 ? (sent / total).clamp(0.0, 1.0) : null;
              uploadStage = total > 0 && sent >= total
                  ? _UploadStage.savingDocuments
                  : _UploadStage.sending;
            });
          }
        });
        draftReference = claim.reference;
      }
      if (!mounted) return;
      setState(() => uploadStage = _UploadStage.savingDetails);
      await api.put<dynamic>('/claims/$draftReference/information', data: {
        'member_number': member.text.trim(),
        'policy_number': policy.text.trim(),
        'description': description.text.trim(),
        'treatment_date': treatmentDate?.toIso8601String().substring(0, 10)
      });
      if (!mounted) return;
      // Continue to OCR, or show the saved draft when extraction was not requested.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => extract
              ? ProcessingScreen(reference: draftReference!)
              : ClaimDetailsScreen(reference: draftReference!),
        ),
      );
    } catch (exception) {
      if (mounted) setState(() => error = readableApiError(exception));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  // Keep the main action visible while the client scrolls through documents or extra details.
  Widget _submissionFooter(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              20, 12, 20, MediaQuery.viewInsetsOf(context).bottom > 0 ? 8 : 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (error != null) ...[
              Text(error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 8),
            ],
            if (busy) ...[
              LinearProgressIndicator(
                  value: uploadStage == _UploadStage.sending ? progress : null),
              const SizedBox(height: 8),
              Text(
                  switch (uploadStage) {
                    _UploadStage.preparing => 'Preparing documents...',
                    _UploadStage.sending => progress == null
                        ? 'Uploading documents...'
                        : 'Uploading documents ${(progress! * 100).floor()}%',
                    _UploadStage.savingDocuments =>
                      'Files sent. Saving your draft...',
                    _UploadStage.savingDetails => 'Saving claim details...',
                  },
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
            ],
            SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: busy || documents.isEmpty ? null : () => _submit(),
                  icon: busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.arrow_forward),
                  label: const Text('Continue'),
                )),
            if (!busy) ...[
              const SizedBox(height: 8),
              Text('Review the details before submitting.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ]),
        ),
      );

  // Additional information stays available without interrupting document selection.
  Widget _additionalDetails() => ExpansionTile(
        title: const Text('Additional details'),
        subtitle: const Text('Member, policy or treatment information'),
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(top: 8, bottom: 16),
        maintainState: true,
        children: [
          TextField(
              controller: member,
              enabled: !busy,
              decoration: const InputDecoration(labelText: 'Member number')),
          const SizedBox(height: 14),
          TextField(
              controller: policy,
              enabled: !busy,
              decoration: const InputDecoration(labelText: 'Policy number')),
          const SizedBox(height: 10),
          ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Treatment date'),
              subtitle: Text(treatmentDate == null
                  ? 'Choose a date'
                  : treatmentDate!.toIso8601String().substring(0, 10)),
              trailing: const Icon(Icons.chevron_right),
              onTap: busy
                  ? null
                  : () async {
                      final chosen = await showDatePicker(
                          context: context,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                          initialDate: treatmentDate ?? DateTime.now());
                      if (chosen != null && mounted) {
                        setState(() => treatmentDate = chosen);
                      }
                    }),
          const SizedBox(height: 10),
          TextField(
              controller: description,
              enabled: !busy,
              minLines: 2,
              maxLines: 4,
              maxLength: 2000,
              decoration: const InputDecoration(
                  labelText: 'Notes', alignLabelWithHint: true)),
        ],
      );

  // Show documents first, with help and draft saving available from the top bar.
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('New claim'), actions: [
          IconButton(
              tooltip: 'Help with documents',
              onPressed: busy
                  ? null
                  : () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const HelpScreen())),
              icon: const Icon(Icons.help_outline)),
          PopupMenuButton<String>(
              tooltip: 'More options',
              enabled: !busy && documents.isNotEmpty,
              onSelected: (_) => _submit(extract: false),
              itemBuilder: (_) => const [
                    PopupMenuItem(
                        value: 'draft', child: Text('Save draft for later'))
                  ]),
        ]),
        bottomNavigationBar: _submissionFooter(context),
        body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            children: [
              Text('Add your documents',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text(
                  'Take a photo or choose your receipts and supporting documents.'),
              const SizedBox(height: 24),
              if (documents.isEmpty)
                Card(
                    child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 40,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                              onPressed: busy ? null : _addDocuments,
                              icon: const Icon(Icons.add),
                              label: const Text('Add documents')),
                          const SizedBox(height: 12),
                          Text('Up to 10 files, 10 MB each',
                              style: Theme.of(context).textTheme.bodySmall),
                        ])))
              else ...[
                Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      Text(
                          '${documents.length} document${documents.length == 1 ? '' : 's'}',
                          style: Theme.of(context).textTheme.titleMedium),
                      TextButton.icon(
                          onPressed: busy ? null : _addDocuments,
                          icon: const Icon(Icons.add),
                          label: const Text('Add documents')),
                    ]),
                ...documents.asMap().entries.map((entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                        child: ListTile(
                      leading: Icon(entry.value.mimeType.startsWith('image/')
                          ? Icons.image_outlined
                          : Icons.description_outlined),
                      title: Text(entry.value.name,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                          '${(entry.value.bytes.length / 1024).toStringAsFixed(0)} KB'),
                      trailing: IconButton(
                          tooltip: 'Remove document',
                          onPressed: busy
                              ? null
                              : () =>
                                  setState(() => documents.removeAt(entry.key)),
                          icon: const Icon(Icons.close)),
                    )))),
              ],
              const SizedBox(height: 24),
              _additionalDetails(),
            ]),
      );
}
