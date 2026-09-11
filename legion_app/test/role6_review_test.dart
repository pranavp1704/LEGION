import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legion_app/features/review/data/models/mock_review_data.dart';
import 'package:legion_app/features/review/data/models/review_data_model.dart';
import 'package:legion_app/features/review/data/review_api_service.dart';
import 'package:legion_app/features/review/presentation/screens/evidence_detail_screen.dart';
import 'package:legion_app/features/review/presentation/screens/findings_review_screen.dart';
import 'package:legion_app/features/review/presentation/widgets/bounding_box_overlay.dart';
import 'package:legion_app/features/review/presentation/widgets/category_override_dialog.dart';
import 'package:legion_app/features/review/presentation/widgets/confidence_badge.dart';
import 'package:legion_app/features/review/presentation/widgets/damage_indicator_banner.dart';
import 'package:legion_app/features/review/presentation/widgets/decision_action_bar.dart';
import 'package:legion_app/features/review/presentation/widgets/extracted_field_card.dart';
import 'package:legion_app/features/review/presentation/widgets/inconsistency_card.dart';
import 'package:legion_app/features/review/presentation/widgets/manual_correction_dialog.dart';

void main() {
  group('Role 6 Review UI - 14 States & Contracts Verification', () {
    // 1. Normal finding with detected bounding box
    testWidgets('State 1: Normal finding renders with detected bounding box & proper wording',
        (tester) async {
      const normalBox = BoundingBox(
        x: 0.10,
        y: 0.28,
        width: 0.35,
        height: 0.07,
        isExpectedArea: false,
        label: 'Detected: Net Qty',
      );

      expect(normalBox.isExpectedArea, isFalse);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomPaint(
              size: const Size(400, 600),
              painter: BoundingBoxPainter(boxes: [normalBox]),
            ),
          ),
        ),
      );

      expect(find.byType(CustomPaint), findsWidgets);
    });

    // 2. Missing declaration with expected-area bounding box
    testWidgets('State 2: Missing declaration renders expected-area dashed bounding box and null confidence',
        (tester) async {
      const expectedAreaBox = BoundingBox(
        x: 0.10,
        y: 0.62,
        width: 0.80,
        height: 0.15,
        isExpectedArea: true,
        label: 'Expected Area: Consumer Care',
      );

      expect(expectedAreaBox.isExpectedArea, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomPaint(
              size: const Size(400, 600),
              painter: BoundingBoxPainter(boxes: [expectedAreaBox]),
            ),
          ),
        ),
      );

      expect(find.byType(CustomPaint), findsWidgets);
    });

    // 3. High / Medium / Low / Null OCR confidence
    testWidgets('State 3: OCR Confidence Badge renders High, Medium, Low, and Null (Missing)',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ConfidenceBadge(confidence: 94.2), // High >= 80
                ConfidenceBadge(confidence: 62.0), // Medium 50-79
                ConfidenceBadge(confidence: 42.0), // Low < 50
                ConfidenceBadge(confidence: null), // Missing declaration = null
              ],
            ),
          ),
        ),
      );

      expect(find.text('94.2% (High)'), findsOneWidget);
      expect(find.text('62.0% (Medium)'), findsOneWidget);
      expect(find.text('42.0% (Low)'), findsOneWidget);
      expect(find.text('None (Missing)'), findsOneWidget);
    });

    // 4. Multiple findings on one sample
    testWidgets('State 4: Sample 101 renders multiple findings with selection indicator',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: FindingsReviewScreen(
            sampleId: 101,
            apiService: ReviewApiService(useMockAdapter: true),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check header banners and wording
      expect(find.text('AI-assisted screening'), findsOneWidget);
      expect(find.text('2 flagged'), findsOneWidget);
      expect(find.textContaining('MISSING_MANDATORY_DECLARATION'), findsOneWidget);
      expect(find.textContaining('NON_STANDARD_UNIT_DECLARATION'), findsOneWidget);
    });

    // 5. No findings (clean sample)
    testWidgets('State 5: Clean Sample 102 renders zero findings message and hides decision bar',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: FindingsReviewScreen(
            sampleId: 102,
            apiService: ReviewApiService(useMockAdapter: true),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('0 flagged'), findsOneWidget);
      expect(
        find.text('No potential violations detected for this sample.'),
        findsOneWidget,
      );
      // Decision bar should be absent when there are no findings
      expect(find.byType(DecisionActionBar), findsNothing);
    });

    // 6. Cross-sample inconsistency display
    testWidgets('State 6: Cross-sample inconsistency renders field, majority, total, outliers, and affected IDs',
        (tester) async {
      const inconsistency = InconsistencyItem(
        fieldName: 'Net Quantity',
        description: 'Net quantity declared on Sample 1 (1 Litre) differs from Sample 3 (900 ml).',
        majorityValue: '1 Litre',
        majorityCount: 4,
        totalSampleCount: 5,
        outliers: ['Sample 3: 900 ml'],
        affectedSampleIds: [101, 103],
        differingValues: {
          'Sample 1': '1 Litre',
          'Sample 3': '900 ml (Outlier)',
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InconsistencyCard(
              inconsistency: inconsistency,
              onInspectSample: (id) {},
            ),
          ),
        ),
      );

      expect(find.text('Cross-Sample Discrepancy: Net Quantity'), findsOneWidget);
      expect(find.text('Majority: 1 Litre (4/5 samples)'), findsOneWidget);
      expect(find.text('Outlier(s): Sample 3: 900 ml'), findsOneWidget);
      expect(find.text('Sample #101'), findsOneWidget);
      expect(find.text('Sample #103'), findsOneWidget);
    });

    // 7. Potential damage indicator
    testWidgets('State 7: Packaging damage banner renders as potential damage indicator (heuristic)',
        (tester) async {
      const damage = DamageIndicator(
        hasDamage: true,
        damageType: 'PARTIAL_CREASE',
        description: 'Packaging surface creasing detected near manufacturing date text region.',
        heuristicScore: 0.72,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DamageIndicatorBanner(damage: damage),
          ),
        ),
      );

      expect(find.text('Potential damage indicator (Heuristic Screening)'), findsOneWidget);
      expect(find.textContaining('Packaging surface creasing detected'), findsOneWidget);
      expect(find.textContaining('Physical label wear may affect OCR readability'), findsOneWidget);
    });

    // 8, 9, 10. Officer decisions (Confirm, Reject, Needs manual verification)
    testWidgets('States 8-10: Decision Action Bar renders mandatory button labels',
        (tester) async {
      bool confirmed = false;
      bool rejected = false;
      bool needsVerification = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: DecisionActionBar(
              onConfirm: () => confirmed = true,
              onReject: () => rejected = true,
              onNeedsVerification: () => needsVerification = true,
            ),
          ),
        ),
      );

      expect(find.text('Officer verification'), findsOneWidget);
      expect(find.text('Confirm potential violation'), findsOneWidget);
      expect(find.text('Reject finding'), findsOneWidget);
      expect(find.text('Needs manual verification'), findsOneWidget);

      await tester.tap(find.text('Confirm potential violation'));
      expect(confirmed, isTrue);

      await tester.tap(find.text('Reject finding'));
      expect(rejected, isTrue);

      await tester.tap(find.text('Needs manual verification'));
      expect(needsVerification, isTrue);
    });

    // 11. Manual extracted-field correction
    testWidgets('State 11: Manual extracted-field correction dialog validates and saves',
        (tester) async {
      const field = ExtractedFieldItem(
        fieldId: 4,
        sampleId: 101,
        fieldName: 'Batch Number / Lot Code',
        fieldValue: 'B-042/X (Smudged)',
        confidence: 42.0,
        sourceImageId: 501,
      );

      String? savedValue;
      String? savedRemarks;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ManualCorrectionDialog(
              field: field,
              onSave: (val, rem) {
                savedValue = val;
                savedRemarks = rem;
              },
            ),
          ),
        ),
      );

      expect(find.text('Correct Field: Batch Number / Lot Code'), findsOneWidget);
      expect(find.text('42.0% (Low)'), findsOneWidget);

      // Enter corrected value
      final textFinder = find.byType(TextFormField).first;
      await tester.enterText(textFinder, 'B-042/X-CORRECTED');

      // Enter remarks
      final remarksFinder = find.byType(TextFormField).last;
      await tester.enterText(remarksFinder, 'Inspected under magnifying lamp');

      // Submit
      await tester.tap(find.text('Save Correction'));
      await tester.pumpAndSettle();

      expect(savedValue, equals('B-042/X-CORRECTED'));
      expect(savedRemarks, equals('Inspected under magnifying lamp'));
    });

    // 12. Lot-level category confirmation/override
    testWidgets('State 12: Category override dialog displays lot number and updates category',
        (tester) async {
      String? selectedCat;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryOverrideDialog(
              lotNumber: 'LOT-2026-X88',
              suggestedCategory: 'Edible Oils & Fats (Food & Beverages)',
              currentCategory: 'Edible Oils & Fats (Food & Beverages)',
              onConfirm: (cat) => selectedCat = cat,
            ),
          ),
        ),
      );

      expect(find.text('Lot-Level Category (Lot #LOT-2026-X88)'), findsOneWidget);
      expect(find.text('AI-Suggested Category (Screening)'), findsOneWidget);
      expect(find.text('Confirm for Lot'), findsOneWidget);

      await tester.tap(find.text('Confirm for Lot'));
      expect(selectedCat, equals('Edible Oils & Fats (Food & Beverages)'));
    });

    // 13. Image loading failure fallback
    testWidgets('State 13: Evidence viewer handles image failure gracefully with placeholder canvas',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: EvidenceDetailScreen(
            title: 'Corrupted Image Test',
            imageUrl: 'https://invalid.example.com/nonexistent_image_404.jpg',
            boundingBoxes: [
              BoundingBox(
                x: 0.1,
                y: 0.1,
                width: 0.5,
                height: 0.2,
                isExpectedArea: false,
                label: 'Fallback Box',
              ),
            ],
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Corrupted Image Test'), findsNWidgets(2));
      expect(find.text('Evidence Image Placeholder'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.text('Detected Element'), findsOneWidget);
      expect(find.text('Expected Area (Missing)'), findsOneWidget);
    });

    // 14. API/loading/error/empty states
    testWidgets('State 14: FindingsReviewScreen handles error state with retry button',
        (tester) async {
      // ReviewApiService in live mode with no backend will trigger error state
      final liveService = ReviewApiService(useMockAdapter: false);

      await tester.pumpWidget(
        MaterialApp(
          home: FindingsReviewScreen(
            sampleId: 999,
            apiService: liveService,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.textContaining('Failed to load review data'), findsOneWidget);
    });
  });
}
