// File purpose: Defines claims, documents, OCR readings, totals, and the values sent for review.

// Read a numeric API value safely whether it arrives as text or a number.
double? _number(dynamic value) =>
    value == null ? null : double.tryParse(value.toString());

class ClaimSummary {
  const ClaimSummary({
    required this.id,
    required this.reference,
    required this.patientName,
    required this.providerName,
    required this.currency,
    required this.status,
    required this.warningCount,
    required this.createdAt,
    this.claimedAmount,
    this.assignedTo,
  });

  final String id, reference, patientName, providerName, currency, status;
  final double? claimedAmount;
  final int warningCount;
  final DateTime createdAt;
  final String? assignedTo;

  factory ClaimSummary.fromJson(Map<String, dynamic> json) => ClaimSummary(
        id: json['id'] as String,
        reference: json['reference'] as String,
        patientName: json['patient_name'] as String? ?? '',
        providerName: json['provider_name'] as String? ?? '',
        claimedAmount: _number(json['claimed_amount']),
        currency: json['currency'] as String? ?? 'MUR',
        status: json['status'] as String,
        warningCount: json['warning_count'] as int? ?? 0,
        createdAt: DateTime.parse(json['created_at'] as String),
        assignedTo: json['assigned_to'] as String?,
      );
}

class ExtractedField {
  const ExtractedField({
    required this.id,
    required this.fieldName,
    required this.normalizedValue,
    required this.confidence,
    required this.extractionMethod,
    this.documentId,
  });

  final String id, fieldName, normalizedValue, extractionMethod;
  final double confidence;
  final String? documentId;

  factory ExtractedField.fromJson(Map<String, dynamic> json) => ExtractedField(
        id: json['id'] as String,
        fieldName: json['field_name'] as String,
        normalizedValue: json['normalized_value'] as String,
        confidence: _number(json['confidence']) ?? 0,
        extractionMethod: json['extraction_method'] as String,
        documentId: json['document_id'] as String?,
      );
}

class ClaimDocument {
  const ClaimDocument({
    required this.id,
    required this.originalName,
    required this.documentType,
    required this.mimeType,
    required this.extractionStatus,
    required this.includeInTotal,
    required this.fields,
    this.extractedAmount,
    this.extractedCurrency,
    this.confirmedAmount,
    this.confirmedCurrency,
    this.clientProposedAmount,
    this.clientProposedCurrency,
    this.clientReportedIncorrectAmount = false,
    this.amountConfidence,
    this.duplicateOf,
    this.extractionNotes,
    this.signedUrl,
  });

  final String id, originalName, documentType, mimeType;
  final String extractionStatus;
  final double? extractedAmount;
  final String? extractedCurrency, confirmedCurrency, clientProposedCurrency;
  final double? confirmedAmount;
  final double? clientProposedAmount;
  final bool clientReportedIncorrectAmount;
  final double? amountConfidence;
  final bool includeInTotal;
  final String? duplicateOf, extractionNotes, signedUrl;
  final List<ExtractedField> fields;

  factory ClaimDocument.fromJson(Map<String, dynamic> json) => ClaimDocument(
        id: json['id'] as String,
        originalName: json['original_name'] as String,
        documentType: json['document_type'] as String,
        mimeType: json['mime_type'] as String,
        extractionStatus: json['extraction_status'] as String? ?? 'PENDING',
        extractedAmount: _number(json['extracted_amount']),
        extractedCurrency: json['extracted_currency'] as String?,
        confirmedAmount: _number(json['confirmed_amount']),
        confirmedCurrency: json['confirmed_currency'] as String?,
        clientProposedAmount: _number(json['client_proposed_amount']),
        clientProposedCurrency: json['client_proposed_currency'] as String?,
        clientReportedIncorrectAmount:
            json['client_reported_incorrect_amount'] == true,
        amountConfidence: _number(json['amount_confidence']),
        includeInTotal: json['include_in_total'] as bool? ?? false,
        duplicateOf: json['duplicate_of'] as String?,
        extractionNotes: json['extraction_notes'] as String?,
        signedUrl: json['signed_url'] as String?,
        // Read each field with a for loop. Missing fields give an empty list.
        fields: [
          for (final item in json['fields'] as List<dynamic>? ?? const [])
            ExtractedField.fromJson(item as Map<String, dynamic>),
        ],
      );
}

class ClaimDetails extends ClaimSummary {
  const ClaimDetails({
    required super.id,
    required super.reference,
    required super.patientName,
    required super.providerName,
    required super.currency,
    required super.status,
    required super.warningCount,
    required super.createdAt,
    required this.documents,
    required this.auditEvents,
    this.availableActions = const [],
    this.informationRequests = const [],
    this.workflow = const {},
    this.information = const {},
    super.claimedAmount,
    super.assignedTo,
  });

  final List<ClaimDocument> documents;
  final List<Map<String, dynamic>> auditEvents;
  final List<String> availableActions;
  final List<Map<String, dynamic>> informationRequests;
  final Map<String, dynamic> workflow;
  final Map<String, dynamic> information;

  factory ClaimDetails.fromJson(Map<String, dynamic> json) {
    final base = ClaimSummary.fromJson(json);
    return ClaimDetails(
      id: base.id,
      reference: base.reference,
      patientName: base.patientName,
      providerName: base.providerName,
      claimedAmount: base.claimedAmount,
      currency: base.currency,
      status: base.status,
      warningCount: base.warningCount,
      createdAt: base.createdAt,
      assignedTo: base.assignedTo,
      availableActions: List<String>.from(json['available_actions'] ?? []),
      informationRequests: [
        for (final request in json['information_requests'] as List? ?? [])
          Map<String, dynamic>.from(request as Map),
      ],
      workflow: Map<String, dynamic>.from(json['workflow'] as Map? ?? {}),
      information: Map<String, dynamic>.from(json['information'] as Map? ?? {}),
      documents: [
        for (final item in json['documents'] as List<dynamic>? ?? const [])
          ClaimDocument.fromJson(item as Map<String, dynamic>),
      ],
      auditEvents: [
        for (final item in json['audit_events'] as List<dynamic>? ?? const [])
          Map<String, dynamic>.from(item as Map),
      ],
    );
  }
}

class DashboardData {
  const DashboardData({
    required this.total,
    required this.processing,
    required this.reviewRequired,
    required this.verified,
    required this.failed,
    required this.recent,
    this.byStatus = const {},
    this.actionRequired = const [],
    this.unassigned = 0,
  });
  final int total, processing, reviewRequired, verified, failed;
  final List<ClaimSummary> recent;
  final Map<String, int> byStatus;
  final List<ClaimSummary> actionRequired;
  final int unassigned;

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        actionRequired: [
          for (final row in json['action_required_claims'] as List? ?? [])
            ClaimSummary.fromJson(Map<String, dynamic>.from(row as Map)),
        ],
        unassigned: json['unassigned'] as int? ?? 0,
        byStatus: Map<String, int>.from(json['by_status'] as Map? ?? {}),
        total: json['total_claims'] as int,
        processing: json['processing'] as int,
        reviewRequired: json['review_required'] as int,
        verified: json['verified'] as int,
        failed: json['processing_failed'] as int,
        recent: [
          for (final item in json['recent_claims'] as List<dynamic>)
            ClaimSummary.fromJson(item as Map<String, dynamic>),
        ],
      );
}

class DocumentConfirmation {
  DocumentConfirmation({
    required this.document,
    required this.include,
    required this.amount,
    required this.currency,
  });
  final ClaimDocument document;
  bool include;
  double? amount;
  String currency;
  bool amountReported = false;

  // Turn the reviewed values into the field names expected by the API.
  Map<String, dynamic> toJson() => {
        'id': document.id,
        'include': include,
        'amount': amount,
        'currency': currency,
      };
}

class FieldCorrection {
  const FieldCorrection({
    required this.id,
    required this.label,
    required this.value,
  });
  final String id, label, value;
  // Turn the reviewed values into the field names expected by the API.
  Map<String, dynamic> toJson() => {'id': id, 'value': value};
}
