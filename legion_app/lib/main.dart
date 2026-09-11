import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/review/presentation/screens/findings_review_screen.dart';

void main() {
  runApp(const LegionApp());
}

class LegionApp extends StatelessWidget {
  const LegionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LEGION — Legal Metrology Inspection',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const FindingsReviewScreen(sampleId: 101),
    );
  }
}
