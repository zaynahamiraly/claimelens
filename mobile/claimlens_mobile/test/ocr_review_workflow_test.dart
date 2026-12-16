// File purpose: Checks conflicting names, OCR review hints, source comparison, and required review values.

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:claimlens/providers/auth_provider.dart';
import 'package:claimlens/providers/claims_provider.dart';
import 'package:claimlens/screens/extracted_info_screen.dart';
import 'package:claimlens/services/api_client.dart';

Map<String, dynamic> document(String id, String patient, double score) => {
      'id': id,
      'original_name': 'invoice-$id.jpg',
      'document_type': 'INVOICE',
      'mime_type': 'image/jpeg',
      'extraction_status': 'COMPLETED',
      'extracted_amount': '800.00',
      'amount_confidence': 0.52,
      'include_in_total': true,
      'fields': [
        {
          'id': '$id-patient',
          'field_name': 'patient_name',
          'normalized_value': patient,
          'confidence': score,
          'extraction_method': 'paddleocr_label_rule'
        },
        {
          'id': '$id-provider',
          'field_name': 'provider_name',
          'normalized_value': 'Example Clinic',
          'confidence': 0.99,
          'extraction_method': 'paddleocr_heading_rule'
        },
      ],
    };

Future<List<String>> openReview(
    WidgetTester tester, List<Map<String, dynamic>> documents) async {
  final paths = <String>[];
  final api = ApiClient();
  api.dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
    paths.add(request.path);
    if (request.path.endsWith('/preview')) {
      handler.resolve(Response(
          requestOptions: request,
          statusCode: 200,
          headers: Headers.fromMap({
            'content-type': ['text/plain']
          }),
          data: utf8.encode('Original document for comparison')));
      return;
    }
    handler.resolve(Response(
        requestOptions: request,
        statusCode: 200,
        data: request.path.endsWith('/settings')
            ? {
                'allowed_currencies': ['MUR']
              }
            : {
                'id': 'qa',
                'reference': 'CLM-QA',
                'status': 'UPLOADED',
                'patient_name': 'Previously saved name',
                'provider_name': 'Example Clinic',
                'created_at': '2026-12-07T00:00:00Z',
                'currency': 'MUR',
                'documents': documents,
              }));
  }));
  await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(api)),
        ChangeNotifierProvider(create: (_) => ClaimsProvider(api)),
      ],
      child: MaterialApp(
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(1.3)),
              child: child!),
          home: const ExtractedInfoScreen(reference: 'CLM-QA'))));
  await tester.pumpAndSettle();
  return paths;
}

Future<void> scrollTo(WidgetTester tester, Finder finder) =>
    tester.scrollUntilVisible(finder, 120,
        scrollable: find
            .descendant(
                of: find.byType(ListView).first,
                matching: find.byType(Scrollable))
            .first);

void main() {
  testWidgets('conflicting patients do not silently select the higher score',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await openReview(tester, [
      document('a', 'Example Person', 0.99),
      document('b', 'Another Person', 0.4)
    ]);
    expect(find.textContaining('Patient names differ between documents'),
        findsOneWidget);
    final patient = find.widgetWithText(TextFormField, 'Patient name');
    await scrollTo(tester, patient);
    expect(tester.widget<TextFormField>(patient).controller!.text, isEmpty);
    expect(find.textContaining('99%'), findsNothing);
    final review = find.text('Review claim total');
    await scrollTo(tester, review);
    await tester.ensureVisible(review);
    await tester.pumpAndSettle();
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(find.text('Review and submit'), findsNothing);
    expect(
        find.text(
            'Enter the patient and provider names after comparing the source documents.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('source readings open authenticated preview without a signed URL',
      (tester) async {
    final paths =
        await openReview(tester, [document('a', 'Example Person', 0.52)]);
    await tester.tap(find.text('Compare source documents'));
    await tester.pumpAndSettle();
    final source = find.widgetWithText(ListTile, 'invoice-a.jpg');
    await tester.ensureVisible(source);
    await tester.pumpAndSettle();
    await tester.tap(source);
    await tester.pumpAndSettle();
    expect(paths, contains('/claims/CLM-QA/documents/a/preview'));
    expect(find.text('Original document for comparison'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'uncertain currency is labelled and nonfinite amounts cannot reach review',
      (tester) async {
    await openReview(tester, [document('a', 'Example Person', 0.52)]);
    final report = find.text('Report incorrect amount');
    await scrollTo(tester, report);
    expect(find.textContaining('(currency not read)'), findsOneWidget);
    expect(find.textContaining('52%'), findsNothing);
    await tester.ensureVisible(report);
    await tester.pumpAndSettle();
    await tester.tap(report);
    await tester.pumpAndSettle();
    final amount = find.widgetWithText(TextFormField, 'Proposed amount');
    await tester.ensureVisible(amount);
    await tester.pumpAndSettle();
    await tester.enterText(amount, 'NaN');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    final review = find.text('Review claim total');
    await scrollTo(tester, review);
    await tester.ensureVisible(review);
    await tester.pumpAndSettle();
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(find.text('Every included document needs a valid amount.'),
        findsOneWidget);
    expect(find.text('Review and submit'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
