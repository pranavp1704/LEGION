import 'package:flutter/material.dart';

/// Semantic colors for LEGION Mobile
/// Incorporates locked thresholds:
/// - High confidence: >= 80
/// - Medium confidence: 50–79
/// - Low confidence: < 50
class AppColors {
  AppColors._();

  // Primary brand palette
  static const Color primary = Color(0xFF1E3A8A); // Deep Slate Navy
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F5F9);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE2E8F0);

  // Confidence Bands (LOCKED: High >= 80, Medium 50-79, Low < 50)
  static const Color confidenceHigh = Color(0xFF16A34A);       // Emerald Green
  static const Color confidenceHighBg = Color(0xFFDCFCE7);
  static const Color confidenceMedium = Color(0xFFD97706);     // Amber
  static const Color confidenceMediumBg = Color(0xFFFEF3C7);
  static const Color confidenceLow = Color(0xFFDC2626);        // Crimson Red
  static const Color confidenceLowBg = Color(0xFFFEE2E2);

  // Severity Colors
  static const Color severityHigh = Color(0xFFDC2626);
  static const Color severityHighBg = Color(0xFFFEE2E2);
  static const Color severityMedium = Color(0xFFEA580C);
  static const Color severityMediumBg = Color(0xFFFFEDD5);
  static const Color severityLow = Color(0xFF2563EB);
  static const Color severityLowBg = Color(0xFFDBEAFE);

  // Status Colors (Mandatory wording: Potential violation)
  static const Color statusPotential = Color(0xFF6366F1);      // Indigo
  static const Color statusPotentialBg = Color(0xFFEEF2FF);
  static const Color statusConfirmed = Color(0xFF059669);      // Dark Emerald
  static const Color statusConfirmedBg = Color(0xFFD1FAE5);
  static const Color statusRejected = Color(0xFF64748B);       // Slate Muted
  static const Color statusRejectedBg = Color(0xFFF1F5F9);
  static const Color statusNeedsVerification = Color(0xFFD97706);
  static const Color statusNeedsVerificationBg = Color(0xFFFEF3C7);

  // Damage Indicator & Inconsistency Colors
  static const Color damageWarning = Color(0xFFB45309);
  static const Color damageWarningBg = Color(0xFFFFFBEB);
  static const Color inconsistencyFlag = Color(0xFF7C3AED);
  static const Color inconsistencyFlagBg = Color(0xFFF5F3FF);

  // Expected Area (Dashed bounding box for missing declaration)
  static const Color expectedAreaBorder = Color(0xFFE11D48); // Rose
  static const Color expectedAreaFill = Color(0x22E11D48);

  // Detected Bounding Box
  static const Color detectedBoxBorder = Color(0xFF2563EB); // Royal Blue
  static const Color detectedBoxFill = Color(0x222563EB);

  /// Helper to get color for confidence value (0-100, or null for missing declaration)
  static Color getConfidenceColor(double? confidence) {
    if (confidence == null) return textMuted;
    final val = confidence <= 1.0 ? confidence * 100 : confidence;
    if (val >= 80.0) return confidenceHigh;
    if (val >= 50.0) return confidenceMedium;
    return confidenceLow;
  }

  /// Helper to get background color for confidence value (0-100, or null for missing declaration)
  static Color getConfidenceBgColor(double? confidence) {
    if (confidence == null) return surfaceMuted;
    final val = confidence <= 1.0 ? confidence * 100 : confidence;
    if (val >= 80.0) return confidenceHighBg;
    if (val >= 50.0) return confidenceMediumBg;
    return confidenceLowBg;
  }

  /// Helper to get semantic label for confidence value (0-100, or null for missing declaration)
  static String getConfidenceBandLabel(double? confidence) {
    if (confidence == null) return 'None (Missing)';
    final val = confidence <= 1.0 ? confidence * 100 : confidence;
    if (val >= 80.0) return 'High';
    if (val >= 50.0) return 'Medium';
    return 'Low';
  }
}
