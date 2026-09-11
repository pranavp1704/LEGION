import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/review_data_model.dart';

/// CustomPainter rendering bounding boxes in normalized coordinates [0.0 - 1.0].
/// Renders:
/// 1. Solid rectangles with blue tags for detected elements.
/// 2. Dashed rectangles with rose tags for explicitly marked expected areas (missing declarations).
class BoundingBoxPainter extends CustomPainter {
  final List<BoundingBox> boxes;
  final bool showLabels;

  BoundingBoxPainter({
    required this.boxes,
    this.showLabels = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final box in boxes) {
      final rect = Rect.fromLTWH(
        box.x * size.width,
        box.y * size.height,
        box.width * size.width,
        box.height * size.height,
      );

      final isExpected = box.isExpectedArea;
      final borderColor = isExpected ? AppColors.expectedAreaBorder : AppColors.detectedBoxBorder;
      final fillColor = isExpected ? AppColors.expectedAreaFill : AppColors.detectedBoxFill;

      // Fill
      final fillPaint = Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill;
      canvas.drawRect(rect, fillPaint);

      // Border
      final borderPaint = Paint()
        ..color = borderColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;

      if (isExpected) {
        // Draw dashed border for expected regions to clearly distinguish from detected boxes
        _drawDashedRect(canvas, rect, borderPaint);
      } else {
        canvas.drawRect(rect, borderPaint);
      }

      // Label Tag Pill
      if (showLabels && (box.label != null && box.label!.isNotEmpty)) {
        final labelText = box.label!;
        final textSpan = TextSpan(
          text: labelText,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
        );

        final textPainter = TextPainter(
          text: textSpan,
          textDirection: TextDirection.ltr,
        )..layout();

        final pillPadding = const EdgeInsets.symmetric(horizontal: 6, vertical: 2);
        final pillWidth = textPainter.width + pillPadding.horizontal;
        final pillHeight = textPainter.height + pillPadding.vertical;

        // Position pill above or inside top-left of rect
        double pillTop = rect.top - pillHeight;
        if (pillTop < 0) {
          pillTop = rect.top; // Keep within canvas if box touches top edge
        }
        final pillLeft = rect.left.clamp(0.0, size.width - pillWidth);

        final pillRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(pillLeft, pillTop, pillWidth, pillHeight),
          const Radius.circular(4),
        );

        final pillPaint = Paint()
          ..color = borderColor
          ..style = PaintingStyle.fill;
        canvas.drawRRect(pillRect, pillPaint);

        textPainter.paint(
          canvas,
          Offset(pillLeft + pillPadding.left, pillTop + pillPadding.top),
        );
      }
    }
  }

  void _drawDashedRect(Canvas canvas, Rect rect, Paint paint, {double dashWidth = 5, double dashSpace = 4}) {
    _drawDashedLine(canvas, rect.topLeft, rect.topRight, paint, dashWidth, dashSpace);
    _drawDashedLine(canvas, rect.topRight, rect.bottomRight, paint, dashWidth, dashSpace);
    _drawDashedLine(canvas, rect.bottomRight, rect.bottomLeft, paint, dashWidth, dashSpace);
    _drawDashedLine(canvas, rect.bottomLeft, rect.topLeft, paint, dashWidth, dashSpace);
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint, double dashWidth, double dashSpace) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final count = ((dx.abs() + dy.abs()) / (dashWidth + dashSpace)).floor();
    final xStep = dx / (count == 0 ? 1 : count);
    final yStep = dy / (count == 0 ? 1 : count);

    for (int i = 0; i < count; i++) {
      final start = Offset(p1.dx + xStep * i, p1.dy + yStep * i);
      final end = Offset(
        start.dx + xStep * (dashWidth / (dashWidth + dashSpace)),
        start.dy + yStep * (dashWidth / (dashWidth + dashSpace)),
      );
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant BoundingBoxPainter oldDelegate) {
    return oldDelegate.boxes != boxes || oldDelegate.showLabels != showLabels;
  }
}
