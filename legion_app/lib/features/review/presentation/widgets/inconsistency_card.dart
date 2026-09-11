import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/review_data_model.dart';

/// Card presenting cross-sample inconsistency anomalies identified by Role 3.
/// Role 6 presents the conflict details and allows the officer to inspect affected samples.
class InconsistencyCard extends StatelessWidget {
  final InconsistencyItem inconsistency;
  final Function(int sampleId)? onInspectSample;

  const InconsistencyCard({
    super.key,
    required this.inconsistency,
    this.onInspectSample,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.inconsistencyFlagBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.inconsistencyFlag.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Flag
          Row(
            children: [
              const Icon(Icons.compare_arrows_rounded, color: AppColors.inconsistencyFlag, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Cross-Sample Discrepancy: ${inconsistency.fieldName}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.inconsistencyFlag,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Description
          Text(
            inconsistency.description,
            style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),

          // Majority & Outlier Distribution Highlights
          if (inconsistency.majorityValue != null &&
              inconsistency.majorityCount != null &&
              inconsistency.totalSampleCount != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.inconsistencyFlag.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.pie_chart_outline, size: 14, color: AppColors.inconsistencyFlag),
                  const SizedBox(width: 6),
                  Text(
                    'Majority: ${inconsistency.majorityValue!} (${inconsistency.majorityCount}/${inconsistency.totalSampleCount} samples)',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (inconsistency.outliers.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F2),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFDA4AF)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 14, color: Color(0xFFE11D48)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Outlier(s): ${inconsistency.outliers.join(', ')}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFBE123C),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Differing values comparison chips
          if (inconsistency.differingValues.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: inconsistency.differingValues.entries.map((entry) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.inconsistencyFlag.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${entry.key}: ',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        entry.value,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.inconsistencyFlag,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),

          // Action to inspect affected samples
          if (onInspectSample != null && inconsistency.affectedSampleIds.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Text(
                  'Affected samples: ',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                ...inconsistency.affectedSampleIds.map((id) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text('Sample #$id', style: const TextStyle(fontSize: 11)),
                      backgroundColor: Colors.white,
                      side: BorderSide(color: AppColors.inconsistencyFlag.withOpacity(0.3)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => onInspectSample!(id),
                    ),
                  );
                }),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
