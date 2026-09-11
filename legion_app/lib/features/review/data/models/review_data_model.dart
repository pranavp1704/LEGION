/// Normalized bounding box representation for overlay rendering.
/// Coordinates are in normalized space [0.0 - 1.0] relative to image width and height.
class BoundingBox {
  final double x;
  final double y;
  final double width;
  final double height;
  final bool isExpectedArea; // True if this represents an expected region for missing declaration
  final String? label;

  const BoundingBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.isExpectedArea = false,
    this.label,
  });

  factory BoundingBox.fromJson(Map<String, dynamic> json) {
    return BoundingBox(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      isExpectedArea: json['is_expected_area'] as bool? ?? false,
      label: json['label'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'is_expected_area': isExpectedArea,
        'label': label,
      };
}

/// Extracted field item from Tesseract OCR analysis (Role 3 output).
class ExtractedFieldItem {
  final int fieldId;
  final int sampleId;
  final String fieldName;
  final String fieldValue;
  final double? confidence; // Normalized 0-100 (null for missing declaration)
  final int? sourceImageId;
  final BoundingBox? boundingBox;
  final bool isManuallyCorrected;
  final String? officerRemarks;

  const ExtractedFieldItem({
    required this.fieldId,
    required this.sampleId,
    required this.fieldName,
    required this.fieldValue,
    this.confidence,
    this.sourceImageId,
    this.boundingBox,
    this.isManuallyCorrected = false,
    this.officerRemarks,
  });

  /// Normalized confidence value ensuring 0-100 scale (or null for missing declaration)
  double? get normalizedConfidence {
    if (confidence == null) return null;
    return confidence! <= 1.0 ? confidence! * 100 : confidence;
  }

  /// Semantic confidence band: High (>= 80), Medium (50–79), Low (< 50), or null for missing declaration
  String? get confidenceBand {
    final val = normalizedConfidence;
    if (val == null) return null;
    if (val >= 80.0) return 'High';
    if (val >= 50.0) return 'Medium';
    return 'Low';
  }

  ExtractedFieldItem copyWith({
    String? fieldValue,
    double? confidence,
    bool? isManuallyCorrected,
    String? officerRemarks,
  }) {
    return ExtractedFieldItem(
      fieldId: fieldId,
      sampleId: sampleId,
      fieldName: fieldName,
      fieldValue: fieldValue ?? this.fieldValue,
      confidence: confidence ?? this.confidence,
      sourceImageId: sourceImageId,
      boundingBox: boundingBox,
      isManuallyCorrected: isManuallyCorrected ?? this.isManuallyCorrected,
      officerRemarks: officerRemarks ?? this.officerRemarks,
    );
  }

  factory ExtractedFieldItem.fromJson(Map<String, dynamic> json) {
    return ExtractedFieldItem(
      fieldId: json['field_id'] as int,
      sampleId: json['sample_id'] as int,
      fieldName: json['field_name'] as String,
      fieldValue: json['field_value'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toDouble(),
      sourceImageId: json['source_image_id'] as int?,
      boundingBox: json['bounding_box'] != null
          ? BoundingBox.fromJson(json['bounding_box'] as Map<String, dynamic>)
          : null,
      isManuallyCorrected: json['is_manually_corrected'] as bool? ?? false,
      officerRemarks: json['officer_remarks'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'field_id': fieldId,
        'sample_id': sampleId,
        'field_name': fieldName,
        'field_value': fieldValue,
        'confidence': confidence,
        'source_image_id': sourceImageId,
        'bounding_box': boundingBox?.toJson(),
        'is_manually_corrected': isManuallyCorrected,
        'officer_remarks': officerRemarks,
      };
}

/// Potential violation item identified by rule engine (Role 3).
/// Starts with status 'POTENTIAL' until officer verifies.
class FindingItem {
  final int findingId;
  final int sampleId;
  final String findingType;
  final String description;
  final String? applicableRule;
  final String severity; // 'LOW', 'MEDIUM', 'HIGH'
  final int? evidenceImageId;
  final String? evidenceImageUrl;
  final String status; // 'POTENTIAL', 'CONFIRMED', 'REJECTED', 'NEEDS_MANUAL_VERIFICATION'
  final BoundingBox? boundingBox;
  final String? officerRemarks;
  final DateTime? createdAt;

  const FindingItem({
    required this.findingId,
    required this.sampleId,
    required this.findingType,
    required this.description,
    this.applicableRule,
    this.severity = 'MEDIUM',
    this.evidenceImageId,
    this.evidenceImageUrl,
    this.status = 'POTENTIAL',
    this.boundingBox,
    this.officerRemarks,
    this.createdAt,
  });

  /// Wording must strictly state "Potential violation" unless confirmed by officer
  String get displayStatusTitle {
    switch (status) {
      case 'CONFIRMED':
        return 'Confirmed potential violation';
      case 'REJECTED':
        return 'Rejected Finding';
      case 'NEEDS_MANUAL_VERIFICATION':
        return 'Needs Manual Verification';
      case 'POTENTIAL':
      default:
        return 'Potential violation';
    }
  }

  bool get isPending => status == 'POTENTIAL';

  FindingItem copyWith({
    String? status,
    String? officerRemarks,
  }) {
    return FindingItem(
      findingId: findingId,
      sampleId: sampleId,
      findingType: findingType,
      description: description,
      applicableRule: applicableRule,
      severity: severity,
      evidenceImageId: evidenceImageId,
      evidenceImageUrl: evidenceImageUrl,
      status: status ?? this.status,
      boundingBox: boundingBox,
      officerRemarks: officerRemarks ?? this.officerRemarks,
      createdAt: createdAt,
    );
  }

  factory FindingItem.fromJson(Map<String, dynamic> json) {
    return FindingItem(
      findingId: json['finding_id'] as int,
      sampleId: json['sample_id'] as int,
      findingType: json['finding_type'] as String,
      description: json['description'] as String,
      applicableRule: json['applicable_rule'] as String?,
      severity: json['severity'] as String? ?? 'MEDIUM',
      evidenceImageId: json['evidence_image_id'] as int?,
      evidenceImageUrl: json['evidence_image_url'] as String?,
      status: json['status'] as String? ?? 'POTENTIAL',
      boundingBox: json['bounding_box'] != null
          ? BoundingBox.fromJson(json['bounding_box'] as Map<String, dynamic>)
          : null,
      officerRemarks: json['officer_remarks'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'finding_id': findingId,
        'sample_id': sampleId,
        'finding_type': findingType,
        'description': description,
        'applicable_rule': applicableRule,
        'severity': severity,
        'evidence_image_id': evidenceImageId,
        'evidence_image_url': evidenceImageUrl,
        'status': status,
        'bounding_box': boundingBox?.toJson(),
        'officer_remarks': officerRemarks,
      };
}

/// Cross-sample inconsistency anomaly computed by Role 3.
/// Role 6 only renders this information.
class InconsistencyItem {
  final String fieldName; // field
  final String description;
  final String? majorityValue;
  final int? majorityCount;
  final int? totalSampleCount;
  final List<String> outliers;
  final List<int> affectedSampleIds;
  final Map<String, String> differingValues; // e.g. {"Sample 1": "500g", "Sample 2": "450g"}

  const InconsistencyItem({
    required this.fieldName,
    required this.description,
    this.majorityValue,
    this.majorityCount,
    this.totalSampleCount,
    this.outliers = const [],
    required this.affectedSampleIds,
    required this.differingValues,
  });

  factory InconsistencyItem.fromJson(Map<String, dynamic> json) {
    return InconsistencyItem(
      fieldName: json['field_name'] as String? ?? json['field'] as String? ?? '',
      description: json['description'] as String? ?? '',
      majorityValue: json['majority_value'] as String?,
      majorityCount: (json['majority_count'] as num?)?.toInt(),
      totalSampleCount: (json['total_sample_count'] as num?)?.toInt(),
      outliers: (json['outliers'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      affectedSampleIds: (json['affected_sample_ids'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          [],
      differingValues: (json['differing_values'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v.toString())) ??
          {},
    );
  }

  Map<String, dynamic> toJson() => {
        'field_name': fieldName,
        'description': description,
        'majority_value': majorityValue,
        'majority_count': majorityCount,
        'total_sample_count': totalSampleCount,
        'outliers': outliers,
        'affected_sample_ids': affectedSampleIds,
        'differing_values': differingValues,
      };
}

/// Optional heuristic packaging damage indicator.
/// Mandatory wording: "Potential damage indicator". Non-blocking.
class DamageIndicator {
  final bool hasDamage;
  final String? damageType; // e.g., 'TORN_LABEL', 'DEFACED_DATE', 'CREASED_TEXT'
  final String? description;
  final double? heuristicScore;

  const DamageIndicator({
    this.hasDamage = false,
    this.damageType,
    this.description,
    this.heuristicScore,
  });

  factory DamageIndicator.fromJson(Map<String, dynamic> json) {
    return DamageIndicator(
      hasDamage: json['has_damage'] as bool? ?? false,
      damageType: json['damage_type'] as String?,
      description: json['description'] as String?,
      heuristicScore: (json['heuristic_score'] as num?)?.toDouble(),
    );
  }
}

/// Sample image metadata
class SampleImageItem {
  final int imageId;
  final int sampleId;
  final String imagePath;
  final String? imageUrl;
  final String imageType; // 'FRONT', 'BACK', 'SIDE', 'DECLARATION', 'OTHER'

  const SampleImageItem({
    required this.imageId,
    required this.sampleId,
    required this.imagePath,
    this.imageUrl,
    this.imageType = 'OTHER',
  });

  factory SampleImageItem.fromJson(Map<String, dynamic> json) {
    return SampleImageItem(
      imageId: json['image_id'] as int,
      sampleId: json['sample_id'] as int,
      imagePath: json['image_path'] as String,
      imageUrl: json['image_url'] as String?,
      imageType: json['image_type'] as String? ?? 'OTHER',
    );
  }
}

/// Top-level consolidated review bundle for a sample.
class ReviewData {
  final int sampleId;
  final int lotId;
  final String lotNumber;
  final String productName;
  final String suggestedCategory; // AI-suggested product category
  final String? confirmedCategory; // Officer confirmed/overridden category
  final List<SampleImageItem> images;
  final List<ExtractedFieldItem> fields;
  final List<FindingItem> findings;
  final List<InconsistencyItem> inconsistencies;
  final DamageIndicator? damageIndicator;

  const ReviewData({
    required this.sampleId,
    required this.lotId,
    required this.lotNumber,
    required this.productName,
    required this.suggestedCategory,
    this.confirmedCategory,
    this.images = const [],
    this.fields = const [],
    this.findings = const [],
    this.inconsistencies = const [],
    this.damageIndicator,
  });

  String get activeCategory => confirmedCategory ?? suggestedCategory;
  bool get isCategoryOverridden => confirmedCategory != null;

  ReviewData copyWith({
    String? confirmedCategory,
    List<ExtractedFieldItem>? fields,
    List<FindingItem>? findings,
    DamageIndicator? damageIndicator,
  }) {
    return ReviewData(
      sampleId: sampleId,
      lotId: lotId,
      lotNumber: lotNumber,
      productName: productName,
      suggestedCategory: suggestedCategory,
      confirmedCategory: confirmedCategory ?? this.confirmedCategory,
      images: images,
      fields: fields ?? this.fields,
      findings: findings ?? this.findings,
      inconsistencies: inconsistencies,
      damageIndicator: damageIndicator ?? this.damageIndicator,
    );
  }

  factory ReviewData.fromJson(Map<String, dynamic> json) {
    return ReviewData(
      sampleId: json['sample_id'] as int,
      lotId: json['lot_id'] as int,
      lotNumber: json['lot_number'] as String? ?? '',
      productName: json['product_name'] as String? ?? '',
      suggestedCategory: json['suggested_category'] as String? ?? 'General Commodity',
      confirmedCategory: json['confirmed_category'] as String?,
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => SampleImageItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      fields: (json['fields'] as List<dynamic>?)
              ?.map((e) => ExtractedFieldItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      findings: (json['findings'] as List<dynamic>?)
              ?.map((e) => FindingItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      inconsistencies: (json['inconsistencies'] as List<dynamic>?)
              ?.map((e) => InconsistencyItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      damageIndicator: json['damage_indicator'] != null
          ? DamageIndicator.fromJson(json['damage_indicator'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// Payload sent to backend when officer takes action on a finding.
class OfficerDecisionPayload {
  final int findingId;
  final String officerName;
  final String decision; // 'CONFIRMED', 'REJECTED', 'NEEDS_MANUAL_VERIFICATION'
  final String? remarks;

  const OfficerDecisionPayload({
    required this.findingId,
    required this.officerName,
    required this.decision,
    this.remarks,
  });

  Map<String, dynamic> toJson() => {
        'finding_id': findingId,
        'officer_name': officerName,
        'decision': decision,
        'remarks': remarks,
      };
}
