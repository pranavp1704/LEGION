import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/mock_review_data.dart';

/// Modal dialog for confirming or manually overriding the AI-suggested product category.
class CategoryOverrideDialog extends StatefulWidget {
  final String lotNumber;
  final String suggestedCategory;
  final String currentCategory;
  final Function(String selectedCategory) onConfirm;

  const CategoryOverrideDialog({
    super.key,
    required this.lotNumber,
    required this.suggestedCategory,
    required this.currentCategory,
    required this.onConfirm,
  });

  @override
  State<CategoryOverrideDialog> createState() => _CategoryOverrideDialogState();
}

class _CategoryOverrideDialogState extends State<CategoryOverrideDialog> {
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.currentCategory;
    if (!MockReviewData.legalMetrologyCategories.contains(_selectedCategory)) {
      _selectedCategory = MockReviewData.legalMetrologyCategories.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.category_outlined, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Lot-Level Category (Lot #${widget.lotNumber})',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AI Suggestion Banner
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.statusPotentialBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.statusPotential.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AI-Suggested Category (Screening)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.statusPotential,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.suggestedCategory,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Select Applicable Legal Metrology Category:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),

            // Category Dropdown
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              items: MockReviewData.legalMetrologyCategories.map((category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(
                    category,
                    style: const TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedCategory = val;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Note: Verification rules apply to all samples in Lot #${widget.lotNumber} based on this confirmed category.',
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            widget.onConfirm(_selectedCategory);
            Navigator.of(context).pop();
          },
          child: const Text('Confirm for Lot'),
        ),
      ],
    );
  }
}
