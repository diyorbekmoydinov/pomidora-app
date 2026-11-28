import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Premium gradient timer halqasi — glow effekti va progress bilan.
class TimerRingPainter extends CustomPainter {
  final double progress; // 0.0 - 1.0
  final Color startColor;
  final Color endColor;
  final Color glowColor;
  final Color trackColor;
  final double strokeWidth;

  TimerRingPainter({
    required this.progress,
    required this.startColor,
    required this.endColor,
    required this.glowColor,
    required this.trackColor,
    this.strokeWidth = 14.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // ── 1. Background Track ──
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final sweepAngle = 2 * pi * progress;
    const startAngle = -pi / 2;

    // ── 2. Glow Effect (Katta blur bilan) ──
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 16
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    // Gradient glow
    glowPaint.shader = SweepGradient(
      startAngle: 0.0,
      endAngle: sweepAngle,
      colors: [
        glowColor.withValues(alpha: 0.0),
        glowColor.withValues(alpha: 0.15),
        glowColor.withValues(alpha: 0.3),
      ],
      stops: const [0.0, 0.5, 1.0],
      transform: GradientRotation(startAngle),
    ).createShader(rect);
    canvas.drawArc(rect, startAngle, sweepAngle, false, glowPaint);

    // ── 3. Main Arc (Gradient) ──
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    arcPaint.shader = SweepGradient(
      startAngle: 0.0,
      endAngle: sweepAngle,
      colors: [startColor, endColor],
      transform: GradientRotation(startAngle),
    ).createShader(rect);
    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);

    // ── 4. Tip Glow (Progress uchidagi yorug'lik) ──
    final tipAngle = startAngle + sweepAngle;
    final tipX = center.dx + radius * cos(tipAngle);
    final tipY = center.dy + radius * sin(tipAngle);
    final tipCenter = Offset(tipX, tipY);

    // Katta glow
    final tipGlowPaint = Paint()
      ..color = endColor.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(tipCenter, strokeWidth / 2 + 4, tipGlowPaint);

    // Kichik yorug' nuqta
    final tipDotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawCircle(tipCenter, 4.0, tipDotPaint);

    // ── 5. Inner Shadow (ichki soya) ──
    final innerShadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.6
      ..color = Colors.white.withValues(alpha: 0.05)
      ..maskFilter = const MaskFilter.blur(BlurStyle.inner, 4);
    canvas.drawArc(rect, startAngle, sweepAngle, false, innerShadowPaint);
  }

  @override
  bool shouldRepaint(TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.startColor != startColor ||
        oldDelegate.endColor != endColor ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Background uchun nafas olish effekti (breathing glow)
class BreathingGlowPainter extends CustomPainter {
  final Color color;
  final double intensity; // 0.0 - 1.0

  BreathingGlowPainter({
    required this.color,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35 * (0.8 + intensity * 0.2);

    final paint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        radius,
        [
          color.withValues(alpha: 0.12 * intensity),
          color.withValues(alpha: 0.05 * intensity),
          color.withValues(alpha: 0.0),
        ],
        [0.0, 0.5, 1.0],
      );

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(BreathingGlowPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.color != color;
  }
}
