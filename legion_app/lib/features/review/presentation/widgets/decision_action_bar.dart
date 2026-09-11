import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Modal dialog capturing officer remarks and decision confirmation.
class OfficerRemarksDialog extends StatefulWidget {
  final String actionTitle;
  final Color actionColor;
  final String findingDescription;
  final Function(String officerName, String remarks) onConfirm;

  const OfficerRemarksDialog({
    super.key,
    required this.actionTitle,
    required this.actionColor,
    required this.findingDescription,
    required this.onConfirm,
  });

  @override
  State<OfficerRemarksDialog> createState() => _OfficerRemarksDialogState();
}

class _OfficerRemarksDialogState extends State<OfficerRemarksDialog> {
  final _nameController = TextEditingController(text: 'Inspector Sharma');
  final _remarksController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onConfirm(
        _nameController.text.trim(),
        _remarksController.text.trim(),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.actionTitle,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: widget.actionColor,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Finding: ${widget.findingDescription}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Officer Name *',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Officer name is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _remarksController,
                decoration: const InputDecoration(
                  labelText: 'Officer Remarks',
                  hintText: 'Enter justification, evidence notes, or statutory remarks',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                maxLines: 3,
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
            backgroundColor: widget.actionColor,
            foregroundColor: Colors.white,
          ),
          onPressed: _submit,
          child: const Text('Record Decision'),
        ),
      ],
    );
  }
}

/// Sticky bottom bar for Officer Verification on selected finding.
/// Mandatory wording: "Officer verification", Confirm / Reject / Needs manual verification.
class DecisionActionBar extends StatelessWidget {
  final VoidCallback onConfirm;
  final VoidCallback onReject;
  final VoidCallback onNeedsVerification;
  final bool isDecisionRecorded;
  final String? currentDecision;

  const DecisionActionBar({
    super.key,
    required this.onConfirm,
    required this.onReject,
    required this.onNeedsVerification,
    this.isDecisionRecorded = false,
    this.currentDecision,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified_user_outlined, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                const Text(
                  'Officer verification',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                if (isDecisionRecorded && currentDecision != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getDecisionBgColor(currentDecision!),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Recorded: $currentDecision',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _getDecisionColor(currentDecision!),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                // Confirm potential violation
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.statusConfirmed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text(
                      'Confirm potential violation',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    onPressed: onConfirm,
                  ),
                ),
                const SizedBox(width: 8),

                // Reject Finding
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.statusRejected,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text(
                      'Reject finding',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    onPressed: onReject,
                  ),
                ),
                const SizedBox(width: 8),

                // Needs Manual Verification
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.statusNeedsVerification,
                      side: const BorderSide(color: AppColors.statusNeedsVerification),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.help_outline, size: 16),
                    label: const Text(
                      'Needs manual verification',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    onPressed: onNeedsVerification,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getDecisionColor(String decision) {
    switch (decision) {
      case 'CONFIRMED':
        return AppColors.statusConfirmed;
      case 'REJECTED':
        return AppColors.statusRejected;
      case 'NEEDS_MANUAL_VERIFICATION':
        return AppColors.statusNeedsVerification;
      default:
        return AppColors.textSecondary;
    }
  }

  Color _getDecisionBgColor(String decision) {
    switch (decision) {
      case 'CONFIRMED':
        return AppColors.statusConfirmedBg;
      case 'REJECTED':
        return AppColors.statusRejectedBg;
      case 'NEEDS_MANUAL_VERIFICATION':
        return AppColors.statusNeedsVerificationBg;
      default:
        return AppColors.surfaceMuted;
    }
  }
}
