// File purpose: Checks the compact claim form, document choices, upload stages, and retries.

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
  RequestOptions? detailsOptions;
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
    detailsOptions = options;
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

// Share the real claim screen with controlled account and network services.
Widget _app(ApiClient api, {double textScale = 1}) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider(api)),
          ChangeNotifierProvider(create: (_) => ClaimsProvider(api)),
        ],
        child: MaterialApp(
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!),
            home: const NewClaimScreen()));

Future<_UploadAdapter> _startUpload(WidgetTester tester,
    {bool extraDetails = false}) async {
  FilePicker.platform = _Picker();
  final api = ApiClient();
  final adapter = _UploadAdapter();
  api.dio.httpClientAdapter = adapter;
  await tester.pumpWidget(_app(api));
  await tester.tap(find.text('Add documents'));
  await tester.pumpAndSettle();
  expect(find.text('Take a photo'), findsOneWidget);
  expect(find.text('Choose photos'), findsOneWidget);
  await tester.tap(find.text('Choose files'));
  await tester.pumpAndSettle();
  expect(find.text('synthetic.pdf'), findsOneWidget);
  if (extraDetails) {
    await tester.tap(find.text('Additional details'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextField, 'Member number'), 'MEMBER-42');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('Continue'));
  await pumpRequests(tester);
  expect(adapter.uploadOptions, isNotNull);
  return adapter;
}

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets(
        'documents come first and Continue fits a small screen at scale $scale',
        (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = FakeViewPadding(bottom: 24);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      await tester.pumpWidget(_app(ApiClient(), textScale: scale));
      await tester.pumpAndSettle();
      final page = find
          .descendant(
              of: find.byType(ListView), matching: find.byType(Scrollable))
          .first;
      await tester.scrollUntilVisible(find.text('Add documents'), 120,
          scrollable: page);
      expect(find.text('Add documents'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      await tester.scrollUntilVisible(find.text('Additional details'), 120,
          scrollable: page);
      expect(find.text('Additional details'), findsOneWidget);
      expect(find.textContaining('OCR'), findsNothing);
      expect(
          tester
              .widget<FilledButton>(
                  find.widgetWithText(FilledButton, 'Continue'))
              .onPressed,
          isNull);
      expect(tester.getBottomLeft(find.text('Continue')).dy,
          lessThanOrEqualTo(776));
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('files and claim details are saved by the same upload request',
      (tester) async {
    final adapter = await _startUpload(tester, extraDetails: true);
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
    expect(find.text('Finishing upload...'), findsOneWidget);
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
    final body = adapter.uploadOptions!.data as FormData;
    expect(
        jsonDecode(body.fields
            .singleWhere((field) => field.key == 'information')
            .value)['member_number'],
        'MEMBER-42');
    expect(adapter.detailsOptions!.method, 'GET');
    expect(find.text('Reading your documents'), findsOneWidget);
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
    await tester.tap(find.text('Continue'));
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

  testWidgets(
      'a stalled upload is cancelled at 45 seconds and a retry keeps its request key',
      (tester) async {
    final adapter = await _startUpload(tester);
    final firstRequest = adapter.uploadOptions!;
    final requestKey = firstRequest.headers['Idempotency-Key'];
    firstRequest.onSendProgress!(99, 100);
    await tester.pump(const Duration(seconds: 44));
    expect(find.text('Uploading documents 99%'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await pumpRequests(tester);
    expect(firstRequest.cancelToken!.isCancelled, isTrue);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(
        find.textContaining('not confirmed within 45 seconds'), findsOneWidget);
    adapter.upload = Completer<ResponseBody>();
    await tester.tap(find.text('Continue'));
    await pumpRequests(tester);
    expect(adapter.uploads, 2);
    expect(adapter.uploadOptions!.headers['Idempotency-Key'], requestKey);
    await tester.pumpWidget(const SizedBox());
  });
}
