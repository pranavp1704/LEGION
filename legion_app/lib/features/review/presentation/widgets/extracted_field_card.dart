import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/review_data_model.dart';
import 'confidence_badge.dart';

/// Card item displaying an extracted declaration field, confidence score/band,
/// and manual correction trigger for the officer.
class ExtractedFieldCard extends StatelessWidget {
  final ExtractedFieldItem field;
  final VoidCallback onCorrect;
  final VoidCallback? onInspectEvidence;

  const ExtractedFieldCard({
    super.key,
    required this.field,
    required this.onCorrect,
    this.onInspectEvidence,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: field.isManuallyCorrected
              ? AppColors.primaryLight
              : AppColors.border,
          width: field.isManuallyCorrected ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Field Name + Confidence Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  field.fieldName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ConfidenceBadge(confidence: field.confidence),
            ],
          ),
          const SizedBox(height: 6),

          // Value Area
          SelectableText(
            field.fieldValue.isEmpty ? '[No text detected]' : field.fieldValue,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: field.fieldValue.isEmpty ? AppColors.textMuted : AppColors.textPrimary,
            ),
          ),

          // Manually Corrected Notice
          if (field.isManuallyCorrected) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.check_circle_outline, size: 14, color: AppColors.primaryLight),
                const SizedBox(width: 4),
                Text(
                  'Manually corrected by officer${(field.officerRemarks != null && field.officerRemarks!.isNotEmpty) ? ' (${field.officerRemarks})' : ''}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.primaryLight,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 4),

          // Action Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (field.boundingBox != null && onInspectEvidence != null)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.crop_free, size: 16, color: AppColors.primaryLight),
                  label: const Text(
                    'View in Image',
                    style: TextStyle(fontSize: 12, color: AppColors.primaryLight),
                  ),
                  onPressed: onInspectEvidence,
                ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.edit_outlined, size: 16, color: AppColors.primary),
                label: const Text(
                  'Correct Value',
                  style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                ),
                onPressed: onCorrect,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
