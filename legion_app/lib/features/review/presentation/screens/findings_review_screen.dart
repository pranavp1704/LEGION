import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/review_data_model.dart';
import '../../data/review_api_service.dart';
import '../widgets/category_override_dialog.dart';
import '../widgets/damage_indicator_banner.dart';
import '../widgets/decision_action_bar.dart';
import '../widgets/extracted_field_card.dart';
import '../widgets/inconsistency_card.dart';
import '../widgets/manual_correction_dialog.dart';
import 'evidence_detail_screen.dart';

/// Main Review and Verification Screen (Role 6 ownership).
/// Enforces mandatory wording:
/// - "AI-assisted screening"
/// - "Potential violation"
/// - "Potential damage indicator"
/// - "Officer verification"
class FindingsReviewScreen extends StatefulWidget {
  final int sampleId;
  final ReviewApiService? apiService;

  const FindingsReviewScreen({
    super.key,
    required this.sampleId,
    this.apiService,
  });

  /// Factory helper for navigation from Role 5 or main app
  static Route route({required int sampleId, ReviewApiService? apiService}) {
    return MaterialPageRoute(
      builder: (_) => FindingsReviewScreen(
        sampleId: sampleId,
        apiService: apiService,
      ),
    );
  }

  @override
  State<FindingsReviewScreen> createState() => _FindingsReviewScreenState();
}

class _FindingsReviewScreenState extends State<FindingsReviewScreen> {
  late final ReviewApiService _apiService;
  late int _currentSampleId;
  ReviewData? _reviewData;
  bool _isLoading = true;
  String? _errorMessage;
  int? _selectedFindingIndex;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ReviewApiService();
    _currentSampleId = widget.sampleId;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _apiService.getSampleReview(_currentSampleId);
      setState(() {
        _reviewData = data;
        _isLoading = false;
        if (data.findings.isNotEmpty) {
          _selectedFindingIndex = 0;
        } else {
          _selectedFindingIndex = null;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load review data: $e';
        _isLoading = false;
      });
    }
  }

  // --- Category Override Handler ---
  void _openCategoryOverrideDialog() {
    if (_reviewData == null) return;
    showDialog(
      context: context,
      builder: (ctx) => CategoryOverrideDialog(
        lotNumber: _reviewData!.lotNumber,
        suggestedCategory: _reviewData!.suggestedCategory,
        currentCategory: _reviewData!.activeCategory,
        onConfirm: (newCategory) async {
          setState(() {
            _reviewData = _reviewData!.copyWith(confirmedCategory: newCategory);
          });
          await _apiService.overrideProductCategory(
            lotId: _reviewData!.lotId,
            category: newCategory,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Lot #${_reviewData!.lotNumber} category updated to: $newCategory')),
            );
          }
        },
      ),
    );
  }

  // --- Manual Field Correction Handler ---
  void _openFieldCorrectionDialog(ExtractedFieldItem field, int index) {
    showDialog(
      context: context,
      builder: (ctx) => ManualCorrectionDialog(
        field: field,
        onSave: (correctedValue, remarks) async {
          final updatedFields = List<ExtractedFieldItem>.from(_reviewData!.fields);
          updatedFields[index] = field.copyWith(
            fieldValue: correctedValue,
            isManuallyCorrected: true,
            officerRemarks: remarks,
          );
          setState(() {
            _reviewData = _reviewData!.copyWith(fields: updatedFields);
          });

          await _apiService.correctExtractedField(
            fieldId: field.fieldId,
            correctedValue: correctedValue,
            remarks: remarks,
          );

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Field "${field.fieldName}" updated')),
            );
          }
        },
      ),
    );
  }

  // --- Decision Action Handlers ---
  void _openDecisionDialog(String decision, String actionTitle, Color actionColor) {
    if (_reviewData == null || _selectedFindingIndex == null) return;
    final finding = _reviewData!.findings[_selectedFindingIndex!];

    showDialog(
      context: context,
      builder: (ctx) => OfficerRemarksDialog(
        actionTitle: actionTitle,
        actionColor: actionColor,
        findingDescription: finding.description,
        onConfirm: (officerName, remarks) async {
          final updatedFindings = List<FindingItem>.from(_reviewData!.findings);
          updatedFindings[_selectedFindingIndex!] = finding.copyWith(
            status: decision,
            officerRemarks: remarks,
          );
          setState(() {
            _reviewData = _reviewData!.copyWith(findings: updatedFindings);
          });

          await _apiService.submitOfficerDecision(
            OfficerDecisionPayload(
              findingId: finding.findingId,
              officerName: officerName,
              decision: decision,
              remarks: remarks,
            ),
          );

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Decision recorded: $decision')),
            );
          }
        },
      ),
    );
  }

  void _inspectEvidence(FindingItem finding) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EvidenceDetailScreen(
          title: 'Evidence: ${finding.findingType}',
          imageUrl: finding.evidenceImageUrl,
          boundingBoxes: finding.boundingBox != null ? [finding.boundingBox!] : [],
          relatedFinding: finding,
        ),
      ),
    );
  }

  void _inspectFieldEvidence(ExtractedFieldItem field) {
    final image = _reviewData?.images.firstWhere(
      (img) => img.imageId == field.sourceImageId,
      orElse: () => _reviewData!.images.isNotEmpty
          ? _reviewData!.images.first
          : const SampleImageItem(imageId: 0, sampleId: 0, imagePath: ''),
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EvidenceDetailScreen(
          title: 'Field: ${field.fieldName}',
          imageUrl: image?.imageUrl,
          boundingBoxes: field.boundingBox != null ? [field.boundingBox!] : [],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Verification & Findings',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              'Sample #$_currentSampleId • Lot: ${_reviewData?.lotNumber ?? "..."} • ${_apiService.useMockAdapter ? "Mock Adapter" : "Live API"}',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.tune),
            tooltip: 'Switch Test Scenario',
            onSelected: (int newSampleId) {
              setState(() {
                _currentSampleId = newSampleId;
                _selectedFindingIndex = null;
              });
              _loadData();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 101,
                child: Text('Sample 101: Multi-Finding & Discrepancies'),
              ),
              const PopupMenuItem(
                value: 102,
                child: Text('Sample 102: Clean Sample (0 Violations)'),
              ),
              const PopupMenuItem(
                value: 103,
                child: Text('Sample 103: Cross-Sample Outlier (900 ml)'),
              ),
              const PopupMenuItem(
                value: 104,
                child: Text('Sample 104: Image Load Failure Fallback'),
              ),
            ],
          ),
          IconButton(
            icon: Icon(
              _apiService.useMockAdapter ? Icons.cloud_off_outlined : Icons.cloud_outlined,
            ),
            tooltip: _apiService.useMockAdapter ? 'Switch to Live API Mode' : 'Switch to Mock Adapter Mode',
            onPressed: () {
              setState(() {
                _apiService.useMockAdapter = !_apiService.useMockAdapter;
              });
              _loadData();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_apiService.useMockAdapter
                      ? 'Mock Adapter mode enabled'
                      : 'Live API mode enabled (connecting to backend)'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload Review Data',
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorView()
              : _buildReviewContent(),
      bottomNavigationBar: _reviewData != null &&
              _selectedFindingIndex != null &&
              _selectedFindingIndex! < _reviewData!.findings.length
          ? DecisionActionBar(
              isDecisionRecorded: !_reviewData!.findings[_selectedFindingIndex!].isPending,
              currentDecision: _reviewData!.findings[_selectedFindingIndex!].status,
              onConfirm: () => _openDecisionDialog(
                'CONFIRMED',
                'Confirm potential violation',
                AppColors.statusConfirmed,
              ),
              onReject: () => _openDecisionDialog(
                'REJECTED',
                'Reject finding',
                AppColors.statusRejected,
              ),
              onNeedsVerification: () => _openDecisionDialog(
                'NEEDS_MANUAL_VERIFICATION',
                'Needs manual verification',
                AppColors.statusNeedsVerification,
              ),
            )
          : null,
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.confidenceLow),
            const SizedBox(height: 12),
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadData, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewContent() {
    final data = _reviewData!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Mandatory Header Banner: AI-Assisted Screening
          _buildAiScreeningBanner(),
          const SizedBox(height: 14),

          // 2. Sample & Lot Header + Product Category Override
          _buildSampleHeaderCard(data),
          const SizedBox(height: 14),

          // 3. Optional Damage Indicator Banner (heuristic, non-blocking)
          if (data.damageIndicator != null && data.damageIndicator!.hasDamage)
            DamageIndicatorBanner(damage: data.damageIndicator!),

          // 4. Cross-Sample Inconsistency Section
          if (data.inconsistencies.isNotEmpty) ...[
            const Text(
              'Cross-Sample Consistency Check',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            ...data.inconsistencies.map((item) => InconsistencyCard(
                  inconsistency: item,
                  onInspectSample: (affectedId) {
                    setState(() {
                      _currentSampleId = affectedId;
                      _selectedFindingIndex = null;
                    });
                    _loadData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Switched to inspect Sample #$affectedId')),
                    );
                  },
                )),
            const SizedBox(height: 14),
          ],

          // 5. Findings Section (Mandatory wording: Potential violation)
          _buildFindingsSection(data),
          const SizedBox(height: 18),

          // 6. Extracted Fields Section (OCR confidence & manual edit)
          _buildExtractedFieldsSection(data),
          const SizedBox(height: 40), // Spacing for bottom action bar
        ],
      ),
    );
  }

  Widget _buildAiScreeningBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.statusPotentialBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.statusPotential.withOpacity(0.3)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome, color: AppColors.statusPotential, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI-assisted screening',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.statusPotential,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'All flagged findings represent potential violations requiring formal officer verification before enforcement action.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSampleHeaderCard(ReviewData data) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sample #${data.sampleId}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Lot: ${data.lotNumber}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            data.productName,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),

          // Commodity Category & Override Button
          Row(
            children: [
              const Icon(Icons.category, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.isCategoryOverridden
                          ? 'Confirmed Category (Officer Override)'
                          : 'Suggested Product Category',
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                    Text(
                      data.activeCategory,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.tune, size: 14),
                label: const Text('Override', style: TextStyle(fontSize: 12)),
                onPressed: _openCategoryOverrideDialog,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFindingsSection(ReviewData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Potential violations',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            Text(
              '${data.findings.length} flagged',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (data.findings.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: Text(
                'No potential violations detected for this sample.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          ...data.findings.asMap().entries.map((entry) {
            final idx = entry.key;
            final finding = entry.value;
            final isSelected = _selectedFindingIndex == idx;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedFindingIndex = idx;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 2.0 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isSelected ? 0.06 : 0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Severity + Status
                    Row(
                      children: [
                        _buildSeverityBadge(finding.severity),
                        const SizedBox(width: 8),
                        _buildStatusBadge(finding.status),
                        const Spacer(),
                        if (finding.boundingBox != null)
                          IconButton(
                            icon: const Icon(Icons.fullscreen, color: AppColors.primaryLight),
                            tooltip: 'Inspect Evidence & BBoxes',
                            onPressed: () => _inspectEvidence(finding),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Title
                    Text(
                      '${finding.displayStatusTitle}: ${finding.findingType}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 4),

                    // Description
                    Text(
                      finding.description,
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),

                    // Applicable Legal Rule
                    if (finding.applicableRule != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Rule: ${finding.applicableRule!}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],

                    // Officer Remarks if already recorded
                    if (finding.officerRemarks != null && finding.officerRemarks!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Officer Remarks: ${finding.officerRemarks!}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],

                    const SizedBox(height: 8),
                    // Evidence thumbnail button
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        side: const BorderSide(color: AppColors.border),
                      ),
                      icon: const Icon(Icons.image_outlined, size: 16),
                      label: const Text('View Evidence & Overlay', style: TextStyle(fontSize: 12)),
                      onPressed: () => _inspectEvidence(finding),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildExtractedFieldsSection(ReviewData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Extracted Fields (OCR)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            Text(
              'Tap "Correct" to edit',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (data.fields.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: Text(
                'No extracted declaration fields available for this sample.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          ...data.fields.asMap().entries.map((entry) {
            final idx = entry.key;
            final field = entry.value;
            return ExtractedFieldCard(
              field: field,
              onCorrect: () => _openFieldCorrectionDialog(field, idx),
              onInspectEvidence: field.boundingBox != null ? () => _inspectFieldEvidence(field) : null,
            );
          }),
      ],
    );
  }

  Widget _buildSeverityBadge(String severity) {
    Color color;
    Color bgColor;
    switch (severity) {
      case 'HIGH':
        color = AppColors.severityHigh;
        bgColor = AppColors.severityHighBg;
        break;
      case 'LOW':
        color = AppColors.severityLow;
        bgColor = AppColors.severityLowBg;
        break;
      case 'MEDIUM':
      default:
        color = AppColors.severityMedium;
        bgColor = AppColors.severityMediumBg;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(4)),
      child: Text(
        severity,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    Color bgColor;
    String label;

    switch (status) {
      case 'CONFIRMED':
        color = AppColors.statusConfirmed;
        bgColor = AppColors.statusConfirmedBg;
        label = 'CONFIRMED';
        break;
      case 'REJECTED':
        color = AppColors.statusRejected;
        bgColor = AppColors.statusRejectedBg;
        label = 'REJECTED';
        break;
      case 'NEEDS_MANUAL_VERIFICATION':
        color = AppColors.statusNeedsVerification;
        bgColor = AppColors.statusNeedsVerificationBg;
        label = 'MANUAL VERIFICATION';
        break;
      case 'POTENTIAL':
      default:
        color = AppColors.statusPotential;
        bgColor = AppColors.statusPotentialBg;
        label = 'POTENTIAL';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(4)),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
