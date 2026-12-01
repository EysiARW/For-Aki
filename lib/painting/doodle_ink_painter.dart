import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Paints a hand-drawn curved fountain-pen ink arrow pointing toward Aki's Polaroid.
final class SketchyArrowPainter extends CustomPainter {
  const SketchyArrowPainter({
    required this.progress,
    required this.color,
    required this.pointUpLeft,
  });

  final double progress;
  final Color color;
  final bool pointUpLeft;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;

    final double w = size.width;
    final double h = size.height;

    final Offset start = pointUpLeft
        ? Offset(w * 0.88, h * 0.82)
        : Offset(w * 0.10, h * 0.34);
    final Offset ctrl = pointUpLeft
        ? Offset(w * 0.48, h * 0.86)
        : Offset(w * 0.54, h * 0.06);
    final Offset tip = pointUpLeft
        ? Offset(w * 0.14, h * 0.22)
        : Offset(w * 0.90, h * 0.62);

    final double shaftT = (progress / 0.78).clamp(0.0, 1.0);
    final Path shaft = Path()..moveTo(start.dx, start.dy);
    const int steps = 16;
    final int active = math.max(1, (steps * shaftT).ceil());
    for (int i = 1; i <= active; i++) {
      final double t = math.min(shaftT, i / steps);
      final double inv = 1.0 - t;
      final double x =
          inv * inv * start.dx + 2 * inv * t * ctrl.dx + t * t * tip.dx;
      final double y =
          inv * inv * start.dy + 2 * inv * t * ctrl.dy + t * t * tip.dy;
      shaft.lineTo(x, y);
    }

    final Paint ink = Paint()
      ..color = color.withValues(alpha: 0.78 * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.85
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(shaft, ink);

    // Sketchy arrowhead draws right after shaft arrives.
    final double headT = ((progress - 0.66) / 0.34).clamp(0.0, 1.0);
    if (headT > 0.01) {
      final double tangent = math.atan2(tip.dy - ctrl.dy, tip.dx - ctrl.dx);
      const double barbLen = 8.5;
      final Offset leftBarb = Offset(
        tip.dx - math.cos(tangent - 0.52) * barbLen * headT,
        tip.dy - math.sin(tangent - 0.52) * barbLen * headT,
      );
      final Offset rightBarb = Offset(
        tip.dx - math.cos(tangent + 0.56) * barbLen * headT,
        tip.dy - math.sin(tangent + 0.56) * barbLen * headT,
      );
      canvas.drawLine(tip, leftBarb, ink);
      canvas.drawLine(tip, rightBarb, ink);
    }
  }

  @override
  bool shouldRepaint(covariant SketchyArrowPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.pointUpLeft != pointUpLeft;
  }
}

/// Paints a delicate organic fountain-pen underline under the featured note.
final class SketchyUnderlinePainter extends CustomPainter {
  const SketchyUnderlinePainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;
    final double endX = size.width * progress;
    final Path path = Path()
      ..moveTo(0, size.height * 0.70)
      ..quadraticBezierTo(
        endX * 0.48,
        size.height * 0.14,
        endX,
        size.height * 0.56,
      );

    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.66 * progress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant SketchyUnderlinePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

/// Paints a tiny hand-drawn ink heart doodle (zero emoji glyphs).
final class SketchyHeartPainter extends CustomPainter {
  const SketchyHeartPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path heart = Path()
      ..moveTo(w * 0.50, h * 0.86)
      ..cubicTo(w * 0.14, h * 0.58, w * 0.08, h * 0.24, w * 0.30, h * 0.16)
      ..cubicTo(w * 0.44, h * 0.11, w * 0.50, h * 0.26, w * 0.50, h * 0.32)
      ..cubicTo(w * 0.52, h * 0.24, w * 0.60, h * 0.12, w * 0.74, h * 0.18)
      ..cubicTo(w * 0.94, h * 0.26, w * 0.84, h * 0.60, w * 0.48, h * 0.88);

    canvas.drawPath(
      heart,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant SketchyHeartPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
