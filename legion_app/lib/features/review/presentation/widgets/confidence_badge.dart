import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Renders OCR confidence according to locked thresholds:
/// - High: >= 80% (Green)
/// - Medium: 50%–79% (Amber)
/// - Low: < 50% (Red)
/// Displays both the numeric confidence and the semantic band label.
class ConfidenceBadge extends StatelessWidget {
  final double? confidence; // Accepts 0.0–1.0, 0–100, or null for missing declaration
  final bool showBandOnly;

  const ConfidenceBadge({
    super.key,
    required this.confidence,
    this.showBandOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    if (confidence == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.remove_circle_outline, size: 11, color: AppColors.textMuted),
            SizedBox(width: 5),
            Text(
              'None (Missing)',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      );
    }

    final normalized = confidence! <= 1.0 ? confidence! * 100 : confidence!;
    final color = AppColors.getConfidenceColor(normalized);
    final bgColor = AppColors.getConfidenceBgColor(normalized);
    final bandLabel = AppColors.getConfidenceBandLabel(normalized);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            showBandOnly
                ? bandLabel
                : '${normalized.toStringAsFixed(1)}% ($bandLabel)',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
