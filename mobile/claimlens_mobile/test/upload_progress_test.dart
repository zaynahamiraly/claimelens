// File purpose: Checks transfer progress, server saving, and upload retry indicators.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:claimlens/providers/auth_provider.dart';
import 'package:claimlens/providers/claims_provider.dart';
import 'package:claimlens/screens/new_claim_screen.dart';
import 'package:claimlens/services/api_client.dart';

// Select a synthetic file without opening a real phone file picker.
class _Picker extends FilePicker {
  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      FilePickerResult([
        PlatformFile(
            name: 'synthetic.pdf',
            size: 5,
            bytes: Uint8List.fromList([37, 80, 68, 70, 45]))
      ]);
}

// Hold the server response so the test can observe a slow save after transfer ends.
class _UploadAdapter implements HttpClientAdapter {
  RequestOptions? uploadOptions;
  Completer<ResponseBody> upload = Completer<ResponseBody>();
  final details = Completer<ResponseBody>();
  int uploads = 0;
  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) {
    if (options.method == 'POST' && options.path == '/claims') {
      uploads++;
      uploadOptions = options;
      return upload.future;
    }
    return details.future;
  }

  @override
  void close({bool force = false}) {}
}

Future<void> pumpRequests(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<_UploadAdapter> _startUpload(WidgetTester tester) async {
  FilePicker.platform = _Picker();
  final api = ApiClient();
  final adapter = _UploadAdapter();
  api.dio.httpClientAdapter = adapter;
  await tester.pumpWidget(MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => AuthProvider(api)),
    ChangeNotifierProvider(create: (_) => ClaimsProvider(api)),
  ], child: const MaterialApp(home: NewClaimScreen())));
  final page = find
      .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
      .first;
  await tester.scrollUntilVisible(find.text('PDF, Word, or image files'), 200,
      scrollable: page);
  await tester.tap(find.text('PDF, Word, or image files'));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(find.text('Upload and extract'), 200,
      scrollable: page);
  await tester.tap(find.text('Upload and extract'));
  await pumpRequests(tester);
  expect(adapter.uploadOptions, isNotNull);
  return adapter;
}

void main() {
  testWidgets(
      'completed transfer shows an indeterminate save, then claim details',
      (tester) async {
    final adapter = await _startUpload(tester);
    adapter.uploadOptions!.onSendProgress!(5, 10);
    await tester.pump();
    expect(find.text('Uploading documents 50%'), findsOneWidget);
    expect(
        tester
            .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator))
            .value,
        .5);

    adapter.uploadOptions!.onSendProgress!(10, 10);
    await tester.pump();
    expect(find.text('Files sent. Saving your draft...'), findsOneWidget);
    expect(find.textContaining('100%'), findsNothing);
    expect(
        tester
            .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator))
            .value,
        isNull);

    adapter.upload.complete(ResponseBody.fromString(
        jsonEncode({
          'id': 'claim',
          'reference': 'CLM-QA',
          'status': 'UPLOADED',
          'created_at': '2026-12-20T00:00:00Z',
          'documents': [],
        }),
        201,
        headers: {
          Headers.contentTypeHeader: ['application/json']
        }));
    await pumpRequests(tester);
    expect(find.text('Saving claim details...'), findsOneWidget);
    expect(
        tester
            .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator))
            .value,
        isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('retry clears the previous completed-transfer indicator',
      (tester) async {
    final adapter = await _startUpload(tester);
    adapter.uploadOptions!.onSendProgress!(10, 10);
    await tester.pump();
    adapter.upload.complete(ResponseBody.fromString('Unavailable', 503));
    await pumpRequests(tester);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    adapter.upload = Completer<ResponseBody>();
    await tester.scrollUntilVisible(find.text('Upload and extract'), 100,
        scrollable: find
            .descendant(
                of: find.byType(ListView), matching: find.byType(Scrollable))
            .first);
    await tester.tap(find.text('Upload and extract'));
    await pumpRequests(tester);
    expect(adapter.uploads, 2);
    expect(find.text('Preparing documents...'), findsOneWidget);
    expect(find.textContaining('100%'), findsNothing);
    expect(
        tester
            .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator))
            .value,
        isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
