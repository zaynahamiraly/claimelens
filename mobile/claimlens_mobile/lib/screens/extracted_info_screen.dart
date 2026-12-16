// File purpose: Lets the client compare OCR readings with each source and report or correct mistakes.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/claim.dart';
import '../providers/claims_provider.dart';
import '../services/api_client.dart';
import 'claim_review_screen.dart';
import '../services/workspace_service.dart';
import 'document_preview_screen.dart';
import '../widgets/ocr_review_hint.dart';

// Defines the extracted info screen used in this part of the app.
class ExtractedInfoScreen extends StatefulWidget {
  const ExtractedInfoScreen({super.key, required this.reference});
  final String reference;
  @override
  State<ExtractedInfoScreen> createState() => _ExtractedInfoScreenState();
}

// Keeps the changing values and actions for this screen or widget.
class _ExtractedInfoScreenState extends State<ExtractedInfoScreen> {
  final patient = TextEditingController();
  final provider = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final confirmations = <DocumentConfirmation>[];
  final amountControllers = <String, TextEditingController>{};
  final fieldControllers = <String, TextEditingController>{};
  ClaimDetails? claim;
  bool loading = true;
  String? error;
  double? patientConfidence;
  double? providerConfidence;
  bool patientNamesConflict = false;
  List<String> allowedCurrencies = [
    'MUR',
    'USD',
    'EUR',
    'GBP',
    'UGX',
    'KES',
    'TZS'
  ];

  // Prepare this screen once when it opens and start any initial loading or listeners.
  @override
  void initState() {
    super.initState();
    _load();
  }

  // Choose a source reading while leaving conflicting patient names for the user to resolve.
  ExtractedField? _bestField(ClaimDetails value, String name) {
    final matches = value.documents
        .expand((document) => document.fields)
        .where((field) => field.fieldName == name)
        .toList()
      ..sort((left, right) => right.confidence.compareTo(left.confidence));
    return matches.isEmpty ? null : matches.first;
  }

  // Load source readings and prepare review fields without silently choosing conflicting patient names.
  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final api = workspaceApi(context);
      final service = context.read<ClaimsProvider>().service;
      final settings = await api.get<Map<String, dynamic>>('/settings');
      allowedCurrencies =
          List<String>.from(settings.data!['allowed_currencies'] as List);
      final value = await service.details(
        widget.reference,
      );
      if (!mounted) return;
      final patientField = _bestField(value, 'patient_name');
      final providerField = _bestField(value, 'provider_name');
      final patientReadings = value.documents
          .expand((d) => d.fields)
          .where((f) =>
              f.fieldName == 'patient_name' &&
              f.normalizedValue.trim().isNotEmpty)
          .map((f) => f.normalizedValue
              .trim()
              .toLowerCase()
              .replaceAll(RegExp(r'\s+'), ' '))
          .toSet();
      patientNamesConflict = patientReadings.length > 1;
      patient.text = patientNamesConflict
          ? ''
          : patientField?.normalizedValue ?? value.patientName;
      provider.text = providerField?.normalizedValue ?? value.providerName;
      patientConfidence =
          patientNamesConflict ? null : patientField?.confidence;
      providerConfidence = providerField?.confidence;
      confirmations.clear();
      for (final document in value.documents) {
        final amount = document.confirmedAmount ?? document.extractedAmount;
        final currency = document.confirmedCurrency ??
            document.extractedCurrency ??
            value.currency;
        confirmations.add(
          DocumentConfirmation(
            document: document,
            include: allowedCurrencies.contains(currency) &&
                document.duplicateOf == null &&
                (document.includeInTotal || amount != null),
            amount: amount,
            currency: allowedCurrencies.contains(currency)
                ? currency
                : allowedCurrencies.first,
          ),
        );
        amountControllers[document.id]?.dispose();
        amountControllers[document.id] = TextEditingController(
          text: amount?.toStringAsFixed(2) ?? '',
        );
        for (final field in document.fields.where(
          (item) => !{
            'patient_name',
            'provider_name',
            'claimed_amount',
            'invoice_total',
          }.contains(item.fieldName),
        )) {
          fieldControllers[field.id]?.dispose();
          fieldControllers[field.id] = TextEditingController(
            text: field.normalizedValue,
          );
        }
      }
      setState(() => claim = value);
    } catch (exception) {
      if (mounted) setState(() => error = readableApiError(exception));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // Release controllers, timers, or listeners owned by this screen when it closes.
  @override
  void dispose() {
    patient.dispose();
    provider.dispose();
    for (final controller in amountControllers.values) {
      controller.dispose();
    }
    for (final controller in fieldControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // Return a form error when a required name is empty or too short.
  String? _required(String? value) =>
      value == null || value.trim().length < 2 ? 'Confirm this value.' : null;

  // Check every included amount and required name before opening the final claim review.
  void _review() {
    // ListView can dispose off-screen FormFields; validate controller values too.
    if (_required(patient.text) != null || _required(provider.text) != null) {
      formKey.currentState?.validate();
      setState(() => error =
          'Enter the patient and provider names after comparing the source documents.');
      return;
    }
    if (!formKey.currentState!.validate()) return;
    for (final confirmation in confirmations) {
      confirmation.amount = double.tryParse(
        amountControllers[confirmation.document.id]!.text.trim(),
      );
      if (confirmation.include &&
          (confirmation.amount == null ||
              !confirmation.amount!.isFinite ||
              confirmation.amount! <= 0)) {
        setState(() => error = 'Every included document needs a valid amount.');
        return;
      }
    }
    if (!confirmations.any((item) => item.include)) {
      setState(() => error = 'Include at least one payable document.');
      return;
    }
    final currencies = confirmations
        .where((item) => item.include)
        .map((item) => item.currency)
        .toSet();
    if (currencies.length != 1) {
      setState(() => error = 'Included documents must use the same currency.');
      return;
    }
    final fieldLabels = {
      for (final field in claim!.documents.expand(
        (document) => document.fields,
      ))
        field.id: field.fieldName.replaceAll('_', ' '),
    };
    final corrections = fieldControllers.entries
        .map(
          (entry) => FieldCorrection(
            id: entry.key,
            label: fieldLabels[entry.key] ?? 'extracted field',
            value: entry.value.text.trim(),
          ),
        )
        .where((field) => field.value.isNotEmpty)
        .toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClaimReviewScreen(
          reference: widget.reference,
          patientName: patient.text.trim(),
          providerName: provider.text.trim(),
          documents: confirmations,
          fields: corrections,
        ),
      ),
    );
  }

  // Build the visible layout from the current values and connect its user actions.
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Confirm extracted information')),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : claim == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(error ?? 'The claim could not be loaded.'),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                            onPressed: _load,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry loading claim')),
                      ]),
                    ),
                  )
                : Form(
                    key: formKey,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(16, 16, 16,
                          16 + MediaQuery.paddingOf(context).bottom),
                      children: [
                        Card(
                          color:
                              Theme.of(context).colorScheme.tertiaryContainer,
                          child: const Padding(
                            padding: EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.fact_check_outlined),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'OCR values are proposals, not final decisions. Compare them with the source documents and correct anything that is wrong.',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (patientNamesConflict) ...[
                          const Text(
                            'Patient names differ between documents. Compare each source and enter the correct patient name.',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                        ],
                        _SourceReadings(
                          reference: widget.reference,
                          documents: claim!.documents,
                          initiallyExpanded: patientNamesConflict,
                        ),
                        const SizedBox(height: 16),
                        _ConfidenceField(
                          controller: patient,
                          label: 'Patient name',
                          confidence: patientConfidence,
                          validator: _required,
                        ),
                        const SizedBox(height: 12),
                        _ConfidenceField(
                          controller: provider,
                          label: 'Provider name',
                          confidence: providerConfidence,
                          validator: _required,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Document amounts',
                          style: Theme.of(
                            context,
                          )
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Include payable evidence only. Medical certificates and duplicate copies should normally be excluded.',
                        ),
                        const SizedBox(height: 12),
                        ...confirmations.map(
                          (item) => _DocumentEditor(
                            reference: widget.reference,
                            allowedCurrencies: allowedCurrencies,
                            item: item,
                            controller: amountControllers[item.document.id]!,
                            fieldControllers: fieldControllers,
                            onChanged: () => setState(() {}),
                          ),
                        ),
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              error!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _review,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Text('Review claim total'),
                          ),
                        ),
                      ],
                    ),
                  ),
      );
}

// Defines the confidence field used in this part of the app.
class _ConfidenceField extends StatelessWidget {
  const _ConfidenceField({
    required this.controller,
    required this.label,
    required this.confidence,
    required this.validator,
  });
  final TextEditingController controller;
  final String label;
  final double? confidence;
  final FormFieldValidator<String> validator;
  // Build the visible layout from the current values and connect its user actions.
  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          helperText: ocrReviewHint(confidence,
              hasReading: controller.text.trim().isNotEmpty),
          helperMaxLines: 3,
        ),
      );
}

// Defines the source readings used in this part of the app.
class _SourceReadings extends StatelessWidget {
  const _SourceReadings(
      {required this.reference,
      required this.documents,
      required this.initiallyExpanded});
  final String reference;
  final List<ClaimDocument> documents;
  final bool initiallyExpanded;

  // Find this document's displayed value for the requested OCR field.
  String reading(ClaimDocument document, String field) {
    final values = document.fields
        .where((f) => f.fieldName == field)
        .map((f) => f.normalizedValue.trim())
        .where((v) => v.isNotEmpty)
        .toSet();
    return values.isEmpty ? 'Not read' : values.join(' / ');
  }

  // Build the visible layout from the current values and connect its user actions.
  @override
  Widget build(BuildContext context) => Card(
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          title: const Text('Compare source documents'),
          subtitle:
              const Text('Check names, dates and totals against the originals'),
          children: documents
              .map((document) => ListTile(
                    isThreeLine: true,
                    title: Text(document.originalName),
                    subtitle: Text(
                        'Patient reading: ${reading(document, 'patient_name')}\nProvider reading: ${reading(document, 'provider_name')}\nDate reading: ${reading(document, 'service_date')}'),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => DocumentPreviewScreen(
                                reference: reference,
                                documentId: document.id,
                                name: document.originalName))),
                  ))
              .toList(),
        ),
      );
}

// Defines the document editor used in this part of the app.
class _DocumentEditor extends StatelessWidget {
  const _DocumentEditor({
    required this.item,
    required this.controller,
    required this.fieldControllers,
    required this.onChanged,
    required this.reference,
    required this.allowedCurrencies,
  });
  final DocumentConfirmation item;
  final String reference;
  final List<String> allowedCurrencies;
  final TextEditingController controller;
  final Map<String, TextEditingController> fieldControllers;
  final VoidCallback onChanged;
  // Build the visible layout from the current values and connect its user actions.
  @override
  Widget build(BuildContext context) {
    final document = item.document;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    document.originalName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Switch(
                  value: item.include,
                  onChanged: document.duplicateOf == null
                      ? (value) {
                          item.include = value;
                          onChanged();
                        }
                      : null,
                ),
              ],
            ),
            Text(document.documentType.replaceAll('_', ' ')),
            TextButton.icon(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => DocumentPreviewScreen(
                            reference: reference,
                            documentId: document.id,
                            name: document.originalName))),
                icon: const Icon(Icons.document_scanner_outlined),
                label: const Text('Compare source document')),
            if (document.duplicateOf != null)
              const Text(
                'Duplicate detected - excluded from total.',
                style: TextStyle(color: Colors.orange),
              ),
            if (document.extractionNotes != null)
              Text(
                document.extractionNotes!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 10),
            if (document.extractedAmount != null) ...[
              Text(
                  'OCR amount: ${document.extractedAmount!.toStringAsFixed(2)} (${document.extractedCurrency ?? 'currency not read'})'),
              TextButton.icon(
                  onPressed: item.include
                      ? () {
                          item.amountReported = true;
                          onChanged();
                        }
                      : null,
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(item.amountReported
                      ? 'Correction will be checked by a claims officer'
                      : 'Report incorrect amount')),
            ],
            if (document.extractedAmount == null)
              const Text(
                  'No amount was read. Enter a proposal only if a payable total is visible in the source. Leave supporting documents excluded.'),
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: TextFormField(
                    controller: controller,
                    enabled: item.include,
                    readOnly: document.extractedAmount != null &&
                        !item.amountReported,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Proposed amount',
                      helperText:
                          '${ocrReviewHint(document.amountConfidence, hasReading: document.extractedAmount != null)}. A claims officer checks your proposal.',
                      helperMaxLines: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: DropdownButtonFormField<String>(
                    initialValue: item.currency,
                    decoration: const InputDecoration(labelText: 'Currency'),
                    items: allowedCurrencies
                        .map(
                          (currency) => DropdownMenuItem(
                            value: currency,
                            child: Text(currency),
                          ),
                        )
                        .toList(),
                    onChanged: item.include
                        ? (value) {
                            if (value != null) {
                              item.currency = value;
                              onChanged();
                            }
                          }
                        : null,
                  ),
                ),
                if (document.extractedCurrency == null &&
                    document.confirmedCurrency == null)
                  const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                          'Currency was not read. Check the selected currency against your document.')),
              ],
            ),
            if (document.fields
                .where(
                  (field) => !{
                    'patient_name',
                    'provider_name',
                    'claimed_amount',
                    'invoice_total',
                  }.contains(field.fieldName),
                )
                .isNotEmpty) ...[
              const Divider(height: 24),
              ...document.fields
                  .where(
                    (field) => !{
                      'patient_name',
                      'provider_name',
                      'claimed_amount',
                      'invoice_total',
                    }.contains(field.fieldName),
                  )
                  .map(
                    (field) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextFormField(
                        controller: fieldControllers[field.id],
                        decoration: InputDecoration(
                          labelText: field.fieldName.replaceAll('_', ' '),
                          helperText: ocrReviewHint(field.confidence,
                              humanCorrected:
                                  field.extractionMethod == 'human_corrected'),
                          helperMaxLines: 3,
                        ),
                      ),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}
