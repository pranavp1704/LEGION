import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/review_data_model.dart';
import 'confidence_badge.dart';

/// Modal dialog for manual correction of an OCR extracted field by the officer.
class ManualCorrectionDialog extends StatefulWidget {
  final ExtractedFieldItem field;
  final Function(String correctedValue, String remarks) onSave;

  const ManualCorrectionDialog({
    super.key,
    required this.field,
    required this.onSave,
  });

  @override
  State<ManualCorrectionDialog> createState() => _ManualCorrectionDialogState();
}

class _ManualCorrectionDialogState extends State<ManualCorrectionDialog> {
  late final TextEditingController _valueController;
  late final TextEditingController _remarksController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _valueController = TextEditingController(text: widget.field.fieldValue);
    _remarksController = TextEditingController(text: widget.field.officerRemarks ?? '');
  }

  @override
  void dispose() {
    _valueController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSave(_valueController.text.trim(), _remarksController.text.trim());
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.edit_note_rounded, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Correct Field: ${widget.field.fieldName}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Confidence Context
              Row(
                children: [
                  const Text('OCR Confidence: ', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ConfidenceBadge(confidence: widget.field.confidence),
                ],
              ),
              const SizedBox(height: 12),

              // Field Value Input
              TextFormField(
                controller: _valueController,
                decoration: const InputDecoration(
                  labelText: 'Corrected Field Value *',
                  hintText: 'Enter verified declaration text',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                maxLines: 3,
                minLines: 1,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Field value cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Officer Remarks Input
              TextFormField(
                controller: _remarksController,
                decoration: const InputDecoration(
                  labelText: 'Officer Remarks / Reason',
                  hintText: 'e.g. Corrected OCR digit error from packaging label',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                maxLines: 2,
              ),
            ],
          ),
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
          onPressed: _submit,
          child: const Text('Save Correction'),
        ),
      ],
    );
  }
}
