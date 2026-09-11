import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/review_data_model.dart';

/// Heuristic packaging damage alert banner.
/// Mandatory wording: "Potential damage indicator" (non-blocking).
class DamageIndicatorBanner extends StatelessWidget {
  final DamageIndicator damage;

  const DamageIndicatorBanner({
    super.key,
    required this.damage,
  });

  @override
  Widget build(BuildContext context) {
    if (!damage.hasDamage) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.damageWarningBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.damageWarning.withOpacity(0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.damageWarning,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Potential damage indicator (Heuristic Screening)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.damageWarning,
                  ),
                ),
                if (damage.description != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    damage.description!,
                    style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                  ),
                ],
                const SizedBox(height: 2),
                const Text(
                  'Note: Physical label wear may affect OCR readability. Verify physically if needed.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
