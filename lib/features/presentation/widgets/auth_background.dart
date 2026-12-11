import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class AuthBackgroundPainter extends CustomPainter {
  const AuthBackgroundPainter({this.backgroundColor = AppTheme.paper});

  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = backgroundColor);

    final upperWave = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.39)
      ..cubicTo(
        size.width * 0.79,
        size.height * 0.47,
        size.width * 0.61,
        size.height * 0.36,
        size.width * 0.42,
        size.height * 0.42,
      )
      ..cubicTo(
        size.width * 0.23,
        size.height * 0.48,
        size.width * 0.13,
        size.height * 0.38,
        0,
        size.height * 0.43,
      )
      ..close();
    canvas.drawPath(
      upperWave,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.deepOlive, AppTheme.primary],
        ).createShader(bounds),
    );

    final upperAccent = Path()
      ..moveTo(size.width * 0.56, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.22)
      ..cubicTo(
        size.width * 0.81,
        size.height * 0.15,
        size.width * 0.73,
        size.height * 0.3,
        size.width * 0.56,
        size.height * 0.24,
      )
      ..close();
    canvas.drawPath(
      upperAccent,
      Paint()..color = AppTheme.secondary.withValues(alpha: 0.25),
    );

    final bottomWave = Path()
      ..moveTo(0, size.height * 0.96)
      ..cubicTo(
        size.width * 0.22,
        size.height * 0.89,
        size.width * 0.39,
        size.height * 0.99,
        size.width * 0.58,
        size.height * 0.94,
      )
      ..cubicTo(
        size.width * 0.78,
        size.height * 0.89,
        size.width * 0.86,
        size.height * 0.97,
        size.width,
        size.height * 0.92,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      bottomWave,
      Paint()..color = AppTheme.primary.withValues(alpha: 0.18),
    );

    _drawLeaves(
      canvas,
      Offset(size.width * 0.08, size.height * 0.12),
      size.width * 0.055,
      Colors.white.withValues(alpha: 0.13),
    );
    _drawLeaves(
      canvas,
      Offset(size.width * 0.72, size.height * 0.94),
      size.width * 0.047,
      AppTheme.primary.withValues(alpha: 0.42),
    );
  }

  void _drawLeaves(Canvas canvas, Offset origin, double scale, Color color) {
    final paint = Paint()..color = color;
    final stem = Path()
      ..moveTo(origin.dx, origin.dy)
      ..cubicTo(
        origin.dx + scale * 0.7,
        origin.dy - scale * 1.2,
        origin.dx + scale * 1.9,
        origin.dy - scale * 2.2,
        origin.dx + scale * 2.6,
        origin.dy - scale * 3.1,
      );
    canvas.drawPath(
      stem,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = scale * 0.08,
    );

    for (var index = 0; index < 3; index++) {
      final distance = scale * (index + 1);
      final leaf = Path()
        ..moveTo(origin.dx + distance * 0.55, origin.dy - distance)
        ..quadraticBezierTo(
          origin.dx + distance * 1.6,
          origin.dy - distance * 2.2,
          origin.dx + distance * 1.85,
          origin.dy - distance * 0.65,
        )
        ..quadraticBezierTo(
          origin.dx + distance * 1.25,
          origin.dy - distance * 0.35,
          origin.dx + distance * 0.55,
          origin.dy - distance,
        )
        ..close();
      canvas.drawPath(leaf, paint);
    }
  }

  @override
  bool shouldRepaint(covariant AuthBackgroundPainter oldDelegate) =>
      backgroundColor != oldDelegate.backgroundColor;
}
