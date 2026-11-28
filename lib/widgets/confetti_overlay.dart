import 'dart:math';
import 'package:flutter/material.dart';

/// Timer tugaganda chiroyli confetti (kon'fetti) animatsiyasi.
/// Lottie o'rniga pure Flutter CustomPainter bilan ishlaydi — tashqi asset kerak emas.
class ConfettiOverlay extends StatefulWidget {
  final VoidCallback? onComplete;

  const ConfettiOverlay({super.key, this.onComplete});

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_ConfettiParticle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _particles = List.generate(80, (_) => _ConfettiParticle(_random));
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete?.call();
        }
      });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _ConfettiPainter(
            particles: _particles,
            progress: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _ConfettiParticle {
  final double x; // 0.0 - 1.0
  final double startY; // boshlang'ich Y
  final double speed; // tushish tezligi
  final double rotation;
  final double rotationSpeed;
  final double size;
  final Color color;
  final double wobble; // chap-o'ng tebranish
  final double wobbleSpeed;

  _ConfettiParticle(Random random)
      : x = random.nextDouble(),
        startY = -random.nextDouble() * 0.3,
        speed = 0.3 + random.nextDouble() * 0.7,
        rotation = random.nextDouble() * pi * 2,
        rotationSpeed = (random.nextDouble() - 0.5) * 8,
        size = 4 + random.nextDouble() * 8,
        color = _confettiColors[random.nextInt(_confettiColors.length)],
        wobble = random.nextDouble() * 40,
        wobbleSpeed = 2 + random.nextDouble() * 4;

  static const _confettiColors = [
    Color(0xFFFF416C), // Red
    Color(0xFFFF4B2B), // Orange-Red
    Color(0xFF00C6FF), // Cyan
    Color(0xFF0072FF), // Blue
    Color(0xFF11998E), // Teal
    Color(0xFF38EF7D), // Green
    Color(0xFFF7971E), // Orange
    Color(0xFFFFD200), // Yellow
    Color(0xFFE040FB), // Purple
    Color(0xFFFF80AB), // Pink
  ];
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // Oxirgi 30% da so'nib ketish
    final opacity = progress > 0.7 ? (1.0 - progress) / 0.3 : 1.0;

    for (final p in particles) {
      final x = p.x * size.width + sin(progress * p.wobbleSpeed * pi * 2) * p.wobble;
      final y = p.startY * size.height + progress * p.speed * size.height * 1.3;

      if (y > size.height) continue;

      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity * 0.85)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation + progress * p.rotationSpeed);

      // Har xil shakllar
      if (p.size > 9) {
        // Yulduzcha
        canvas.drawCircle(Offset.zero, p.size * 0.4, paint);
      } else if (p.size > 6) {
        // To'rtburchak
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
            const Radius.circular(1),
          ),
          paint,
        );
      } else {
        // Kichik doira
        canvas.drawCircle(Offset.zero, p.size * 0.3, paint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.progress != progress;
}
