import 'review_data_model.dart';

/// Isolated mock data adapter providing realistic Legal Metrology (LMPC) inspection scenarios.
/// Kept explicitly separate from the production API path.
class MockReviewData {
  MockReviewData._();

  static ReviewData getMockSampleReview(int sampleId) {
    // Scenario 2: Clean sample with ZERO violations/findings
    if (sampleId == 102) {
      return ReviewData(
        sampleId: 102,
        lotId: 42,
        lotNumber: 'LOT-2026-X88',
        productName: 'Fortified Sunflower Oil (1 Litre Pack)',
        suggestedCategory: 'Edible Oils & Fats (Food & Beverages)',
        images: [
          const SampleImageItem(
            imageId: 503,
            sampleId: 102,
            imagePath: 'sample_images/sample_102_back.jpg',
            imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=800&q=80',
            imageType: 'DECLARATION',
          ),
        ],
        fields: const [
          ExtractedFieldItem(
            fieldId: 10,
            sampleId: 102,
            fieldName: 'Maximum Retail Price (MRP)',
            fieldValue: '₹175.00 (Incl. of all taxes)',
            confidence: 96.5,
            sourceImageId: 503,
          ),
          ExtractedFieldItem(
            fieldId: 11,
            sampleId: 102,
            fieldName: 'Net Quantity',
            fieldValue: '1 Litre',
            confidence: 92.0,
            sourceImageId: 503,
          ),
          ExtractedFieldItem(
            fieldId: 12,
            sampleId: 102,
            fieldName: 'Date of Manufacture',
            fieldValue: '01/2026',
            confidence: 88.0,
            sourceImageId: 503,
          ),
          ExtractedFieldItem(
            fieldId: 13,
            sampleId: 102,
            fieldName: 'Consumer Care Details',
            fieldValue: 'care@sunriseagro.com | Toll Free: 1800-200-4242',
            confidence: 89.5,
            sourceImageId: 503,
          ),
        ],
        findings: const [], // ZERO findings
        inconsistencies: const [],
        damageIndicator: null, // No damage
      );
    }

    // Scenario 3: Image loading failure testing
    if (sampleId == 104) {
      return ReviewData(
        sampleId: 104,
        lotId: 42,
        lotNumber: 'LOT-2026-X88',
        productName: 'Fortified Sunflower Oil (1 Litre Pack)',
        suggestedCategory: 'Edible Oils & Fats (Food & Beverages)',
        images: [
          const SampleImageItem(
            imageId: 504,
            sampleId: 104,
            imagePath: 'sample_images/sample_104_corrupted.jpg',
            imageUrl: 'https://invalid.example.com/nonexistent_image_404.jpg', // Triggers image errorBuilder
            imageType: 'DECLARATION',
          ),
        ],
        fields: const [
          ExtractedFieldItem(
            fieldId: 21,
            sampleId: 104,
            fieldName: 'Maximum Retail Price (MRP)',
            fieldValue: '₹175.00',
            confidence: 85.0,
            sourceImageId: 504,
            boundingBox: BoundingBox(
              x: 0.55,
              y: 0.15,
              width: 0.38,
              height: 0.08,
              isExpectedArea: false,
              label: 'MRP (Layout Preview)',
            ),
          ),
        ],
        findings: const [
          FindingItem(
            findingId: 804,
            sampleId: 104,
            findingType: 'OFFLINE_EVIDENCE_UNAVAILABLE',
            description: 'Network or storage retrieval failed for evidence frame. Bounding box overlay rendered on fallback canvas.',
            applicableRule: 'Statutory Verification Record Note',
            severity: 'LOW',
            evidenceImageId: 504,
            evidenceImageUrl: 'https://invalid.example.com/nonexistent_image_404.jpg',
            status: 'POTENTIAL',
            boundingBox: BoundingBox(
              x: 0.55,
              y: 0.15,
              width: 0.38,
              height: 0.08,
              isExpectedArea: false,
              label: 'MRP (Layout Preview)',
            ),
          ),
        ],
      );
    }

    // Scenario 4: Cross-Sample Outlier (Sample 103 declares 900 ml vs Majority 1 Litre)
    if (sampleId == 103) {
      return ReviewData(
        sampleId: 103,
        lotId: 42,
        lotNumber: 'LOT-2026-X88',
        productName: 'Fortified Sunflower Oil (1 Litre Pack)',
        suggestedCategory: 'Edible Oils & Fats (Food & Beverages)',
        images: [
          const SampleImageItem(
            imageId: 505,
            sampleId: 103,
            imagePath: 'sample_images/sample_103_back.jpg',
            imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=800&q=80',
            imageType: 'DECLARATION',
          ),
        ],
        fields: const [
          ExtractedFieldItem(
            fieldId: 31,
            sampleId: 103,
            fieldName: 'Maximum Retail Price (MRP)',
            fieldValue: '₹175.00',
            confidence: 93.0,
            sourceImageId: 505,
          ),
          ExtractedFieldItem(
            fieldId: 32,
            sampleId: 103,
            fieldName: 'Net Quantity',
            fieldValue: '900 ml',
            confidence: 91.5,
            sourceImageId: 505,
            boundingBox: BoundingBox(
              x: 0.10,
              y: 0.28,
              width: 0.35,
              height: 0.07,
              isExpectedArea: false,
              label: 'Detected: Net Qty (900 ml)',
            ),
          ),
        ],
        findings: const [
          FindingItem(
            findingId: 805,
            sampleId: 103,
            findingType: 'LOT_QUANTITY_DISCREPANCY',
            description:
                'Declared net quantity (900 ml) diverges from lot standard (1 Litre). Detected as cross-sample outlier.',
            applicableRule: 'Legal Metrology (Packaged Commodities) Rules, 2011 — Rule 24',
            severity: 'HIGH',
            evidenceImageId: 505,
            evidenceImageUrl:
                'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=800&q=80',
            status: 'POTENTIAL',
            boundingBox: BoundingBox(
              x: 0.10,
              y: 0.28,
              width: 0.35,
              height: 0.07,
              isExpectedArea: false,
              label: 'Detected: Net Qty (900 ml)',
            ),
          ),
        ],
        inconsistencies: const [
          InconsistencyItem(
            fieldName: 'Net Quantity',
            description:
                'Sample 3 declares 900 ml, deviating from the 4 other lot samples declaring 1 Litre.',
            majorityValue: '1 Litre',
            majorityCount: 4,
            totalSampleCount: 5,
            outliers: ['Sample 3: 900 ml'],
            affectedSampleIds: [101, 103],
            differingValues: {
              'Sample 1': '1 Litre',
              'Sample 2': '1 Litre',
              'Sample 3': '900 ml (This Sample)',
              'Sample 4': '1 Litre',
              'Sample 5': '1 Litre',
            },
          ),
        ],
        damageIndicator: null,
      );
    }

    // Scenario 1 (Default): Full comprehensive test scenario covering all 14 review states
    return ReviewData(
      sampleId: sampleId,
      lotId: 42,
      lotNumber: 'LOT-2026-X88',
      productName: 'Fortified Sunflower Oil (1 Litre Pack)',
      suggestedCategory: 'Edible Oils & Fats (Food & Beverages)',
      images: [
        SampleImageItem(
          imageId: 501,
          sampleId: sampleId,
          imagePath: 'sample_images/sample_${sampleId}_back.jpg',
          imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=800&q=80',
          imageType: 'DECLARATION',
        ),
        SampleImageItem(
          imageId: 502,
          sampleId: sampleId,
          imagePath: 'sample_images/sample_${sampleId}_front.jpg',
          imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=800&q=80',
          imageType: 'FRONT',
        ),
      ],
      fields: [
        const ExtractedFieldItem(
          fieldId: 1,
          sampleId: 101,
          fieldName: 'Maximum Retail Price (MRP)',
          fieldValue: '₹175.00 (Incl. of all taxes)',
          confidence: 94.2, // High >= 80
          sourceImageId: 501,
          boundingBox: BoundingBox(
            x: 0.55,
            y: 0.15,
            width: 0.38,
            height: 0.08,
            isExpectedArea: false,
            label: 'Detected: MRP',
          ),
        ),
        const ExtractedFieldItem(
          fieldId: 2,
          sampleId: 101,
          fieldName: 'Net Quantity',
          fieldValue: '1 Litre',
          confidence: 88.5, // High >= 80
          sourceImageId: 501,
          boundingBox: BoundingBox(
            x: 0.10,
            y: 0.28,
            width: 0.35,
            height: 0.07,
            isExpectedArea: false,
            label: 'Detected: Net Qty',
          ),
        ),
        const ExtractedFieldItem(
          fieldId: 3,
          sampleId: 101,
          fieldName: 'Date of Manufacture / Packing',
          fieldValue: '01/2026',
          confidence: 62.0, // Medium (50–79)
          sourceImageId: 501,
          boundingBox: BoundingBox(
            x: 0.55,
            y: 0.28,
            width: 0.32,
            height: 0.06,
            isExpectedArea: false,
            label: 'Detected: Mfg Date',
          ),
        ),
        const ExtractedFieldItem(
          fieldId: 4,
          sampleId: 101,
          fieldName: 'Batch Number / Lot Code',
          fieldValue: 'B-042/X (Smudged)',
          confidence: 42.0, // Low (< 50)
          sourceImageId: 501,
          boundingBox: BoundingBox(
            x: 0.10,
            y: 0.38,
            width: 0.30,
            height: 0.06,
            isExpectedArea: false,
            label: 'Detected: Batch',
          ),
        ),
        const ExtractedFieldItem(
          fieldId: 5,
          sampleId: 101,
          fieldName: 'Manufacturer Name & Address',
          fieldValue: 'Sunrise Agro Foods Ltd, Plot 42, Industrial Area, Pune - 411028, Maharashtra, India',
          confidence: 83.1, // High >= 80
          sourceImageId: 501,
          boundingBox: BoundingBox(
            x: 0.10,
            y: 0.46,
            width: 0.80,
            height: 0.12,
            isExpectedArea: false,
            label: 'Detected: Manufacturer',
          ),
        ),
        const ExtractedFieldItem(
          fieldId: 6,
          sampleId: 101,
          fieldName: 'Consumer Care Details',
          fieldValue: 'NOT FOUND / MISSING',
          confidence: null, // Locked contract: Missing declaration confidence is null!
          sourceImageId: 501,
          boundingBox: BoundingBox(
            x: 0.10,
            y: 0.62,
            width: 0.80,
            height: 0.15,
            isExpectedArea: true, // Expected area for missing declaration
            label: 'Expected Area: Consumer Care',
          ),
        ),
      ],
      findings: [
        const FindingItem(
          findingId: 801,
          sampleId: 101,
          findingType: 'MISSING_MANDATORY_DECLARATION',
          description:
              'Consumer Care email, telephone number, or postal address not detected on principal display or declaration panel.',
          applicableRule: 'Legal Metrology (Packaged Commodities) Rules, 2011 — Rule 6(1)(e)',
          severity: 'HIGH',
          evidenceImageId: 501,
          evidenceImageUrl:
              'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=800&q=80',
          status: 'POTENTIAL',
          boundingBox: BoundingBox(
            x: 0.10,
            y: 0.62,
            width: 0.80,
            height: 0.15,
            isExpectedArea: true, // Expected area (dashed box)
            label: 'Expected Area: Consumer Care',
          ),
        ),
        const FindingItem(
          findingId: 802,
          sampleId: 101,
          findingType: 'NON_STANDARD_UNIT_DECLARATION',
          description:
              'Net quantity declaration uses non-standard abbreviation or casing format instead of standard SI unit representation.',
          applicableRule: 'Legal Metrology (Packaged Commodities) Rules, 2011 — Rule 11 & Schedule 3',
          severity: 'MEDIUM',
          evidenceImageId: 501,
          evidenceImageUrl:
              'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=800&q=80',
          status: 'POTENTIAL',
          boundingBox: BoundingBox(
            x: 0.10,
            y: 0.28,
            width: 0.35,
            height: 0.07,
            isExpectedArea: false, // Detected box (solid box)
            label: 'Detected: Net Qty Unit',
          ),
        ),
      ],
      inconsistencies: [
        const InconsistencyItem(
          fieldName: 'Net Quantity',
          description:
              'Net quantity declared on Sample 1 (1 Litre) differs from Sample 3 (900 ml) captured in the same lot inspection.',
          majorityValue: '1 Litre',
          majorityCount: 4,
          totalSampleCount: 5,
          outliers: ['Sample 3: 900 ml'],
          affectedSampleIds: [101, 103],
          differingValues: {
            'Sample 1': '1 Litre',
            'Sample 2': '1 Litre',
            'Sample 3': '900 ml (Outlier)',
            'Sample 4': '1 Litre',
            'Sample 5': '1 Litre',
          },
        ),
      ],
      damageIndicator: const DamageIndicator(
        hasDamage: true,
        damageType: 'PARTIAL_CREASE',
        description: 'Packaging surface creasing detected near manufacturing date text region.',
        heuristicScore: 0.72,
      ),
    );
  }

  /// Available commodity categories under Legal Metrology for officer manual override
  static const List<String> legalMetrologyCategories = [
    'Food & Beverages (General)',
    'Edible Oils & Fats (Food & Beverages)',
    'Cosmetics & Personal Care',
    'Pharmaceuticals & Medical Devices',
    'Electronics & Electrical Appliances',
    'Textiles & Garments',
    'Automotive Oils & Lubricants',
    'General Packaged Commodities',
  ];
}
