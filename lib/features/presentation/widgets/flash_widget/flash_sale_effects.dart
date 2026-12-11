import 'dart:math' as math;

import 'package:flutter/material.dart';

class FlashSaleGlowOrb extends StatelessWidget {
  const FlashSaleGlowOrb({
    super.key,
    required this.size,
    required this.opacity,
    required this.color,
  });

  final double size;
  final double opacity;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    ),
  );
}

class FlashSaleParticlesPainter extends CustomPainter {
  FlashSaleParticlesPainter({
    required this.ambientController,
    required this.showcaseController,
    required this.gold,
    required this.brightGold,
  }) : super(
         repaint: Listenable.merge([ambientController, showcaseController]),
       );

  static const _dust = [
    Offset(0.08, 0.12),
    Offset(0.22, 0.31),
    Offset(0.89, 0.18),
    Offset(0.74, 0.37),
    Offset(0.13, 0.57),
    Offset(0.93, 0.63),
    Offset(0.33, 0.79),
    Offset(0.81, 0.88),
    Offset(0.54, 0.21),
    Offset(0.06, 0.9),
    Offset(0.96, 0.42),
    Offset(0.43, 0.93),
    Offset(0.63, 0.52),
    Offset(0.26, 0.67),
  ];

  final AnimationController ambientController;
  final AnimationController showcaseController;
  final Color gold;
  final Color brightGold;

  @override
  void paint(Canvas canvas, Size size) {
    final ambient = ambientController.value;
    final finalSparkle = math.sin(
      math.pi * ((showcaseController.value - 0.82) / 0.18).clamp(0.0, 1.0),
    );
    for (var index = 0; index < _dust.length; index++) {
      final point = _dust[index];
      final drift = (ambient + index * 0.071) % 1;
      final x = ((point.dx + drift * 0.12) % 0.9 + 0.05) * size.width;
      final y = ((point.dy + drift * 0.16) % 0.9 + 0.05) * size.height;
      final twinkle =
          0.5 + 0.5 * math.sin((ambient * 2 + index * 0.31) * math.pi * 2);
      final radius = 0.7 + (index % 3) * 0.45 + twinkle * 0.5;
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()
          ..color = gold.withValues(alpha: 0.12 + twinkle * 0.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    }

    final streakProgress = (ambient * 1.35) % 1;
    final streakStart = Offset(
      size.width * (streakProgress * 1.25 - 0.2),
      size.height * (0.28 + streakProgress * 0.55),
    );
    final streakRect = Rect.fromPoints(
      streakStart,
      streakStart + Offset(size.width * 0.2, -size.height * 0.18),
    );
    canvas.drawLine(
      streakStart,
      streakStart + Offset(size.width * 0.2, -size.height * 0.18),
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            gold.withValues(alpha: 0.13),
            Colors.transparent,
          ],
        ).createShader(streakRect)
        ..strokeWidth = 1.2,
    );

    final sparkleCenters = [
      Offset(size.width * 0.12, size.height * 0.39),
      Offset(size.width * 0.88, size.height * 0.5),
      Offset(size.width * 0.18, size.height * 0.75),
      Offset(size.width * 0.84, size.height * 0.78),
    ];
    for (var index = 0; index < sparkleCenters.length; index++) {
      final phase = (ambient + index * 0.23) % 1;
      final twinkle = 0.5 + 0.5 * math.sin(phase * math.pi * 2);
      final size = 2.2 + twinkle * 1.8 + finalSparkle * 2.2;
      _drawStar(
        canvas,
        sparkleCenters[index],
        size,
        phase * math.pi,
        (0.2 + twinkle * 0.24 + finalSparkle * 0.42).clamp(0.0, 0.9),
        index.isEven ? brightGold : gold,
      );
    }
  }

  void _drawStar(
    Canvas canvas,
    Offset center,
    double size,
    double rotation,
    double opacity,
    Color color,
  ) {
    final path = Path()
      ..moveTo(0, -size)
      ..lineTo(size * 0.24, -size * 0.24)
      ..lineTo(size, 0)
      ..lineTo(size * 0.24, size * 0.24)
      ..lineTo(0, size)
      ..lineTo(-size * 0.24, size * 0.24)
      ..lineTo(-size, 0)
      ..lineTo(-size * 0.24, -size * 0.24)
      ..close();
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant FlashSaleParticlesPainter oldDelegate) =>
      ambientController != oldDelegate.ambientController ||
      showcaseController != oldDelegate.showcaseController ||
      gold != oldDelegate.gold ||
      brightGold != oldDelegate.brightGold;
}
