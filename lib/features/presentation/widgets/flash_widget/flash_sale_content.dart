import 'dart:math' as math;

import 'package:flutter/material.dart';

class FlashSaleBrandRow extends StatelessWidget {
  const FlashSaleBrandRow({
    super.key,
    required this.scale,
    required this.cream,
    required this.champagne,
  });

  final double scale;
  final Color cream;
  final Color champagne;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(Icons.eco_rounded, color: champagne, size: 16 * scale),
      SizedBox(width: 7 * scale),
      Text(
        'OLIVIA',
        style: TextStyle(
          color: cream,
          fontSize: 13 * scale,
          fontWeight: FontWeight.w800,
          letterSpacing: 3 * scale,
        ),
      ),
      const Spacer(),
      Container(
        padding: EdgeInsets.symmetric(
          horizontal: 10 * scale,
          vertical: 4 * scale,
        ),
        decoration: BoxDecoration(
          color: champagne.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: champagne.withValues(alpha: 0.38)),
        ),
        child: Text(
          'LIMITED TIME',
          style: TextStyle(
            color: champagne,
            fontSize: 7 * scale,
            fontWeight: FontWeight.w700,
            letterSpacing: 1 * scale,
          ),
        ),
      ),
    ],
  );
}

class FlashSaleHeading extends StatelessWidget {
  const FlashSaleHeading({
    super.key,
    required this.scale,
    required this.ambientController,
    required this.showcaseController,
    required this.cream,
    required this.champagne,
    required this.brightGold,
  });

  final double scale;
  final AnimationController ambientController;
  final AnimationController showcaseController;
  final Color cream;
  final Color champagne;
  final Color brightGold;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([ambientController, showcaseController]),
    builder: (context, _) {
      const title = 'FLASH SALE!';
      final timeline = showcaseController.value;
      final ambient = ambientController.value;
      final finalSparkle = math.sin(
        math.pi * ((timeline - 0.82) / 0.18).clamp(0.0, 1.0),
      );
      final pulse = 1 + math.sin(ambient * math.pi * 2) * 0.012;
      final shimmer = (ambient * 1.8) % 1;
      final letters = <Widget>[];

      for (var index = 0; index < title.length; index++) {
        final begin = 0.14 + index * 0.014;
        final letterProgress = Interval(
          begin,
          begin + 0.15,
          curve: Curves.easeOutBack,
        ).transform(timeline);
        letters.add(
          Opacity(
            opacity: letterProgress.clamp(0.0, 1.0).toDouble(),
            child: Transform.translate(
              offset: Offset(0, (1 - letterProgress) * 15 * scale),
              child: Text(
                title[index],
                style: TextStyle(
                  color: champagne,
                  fontSize: 28 * scale,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2 * scale,
                  height: 1.1,
                  shadows: [
                    Shadow(
                      color: champagne.withValues(
                        alpha: 0.3 + finalSparkle * 0.45,
                      ),
                      blurRadius: 12 + finalSparkle * 12,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return Semantics(
        label: 'FLASH SALE!',
        excludeSemantics: true,
        child: Transform.scale(
          scale: pulse + finalSparkle * 0.025,
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment(-1 + shimmer * 2, -0.5),
              end: Alignment(1 + shimmer * 2, 0.5),
              colors: [brightGold, cream, champagne, brightGold],
              stops: const [0, 0.36, 0.54, 1],
            ).createShader(bounds),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: letters),
            ),
          ),
        ),
      );
    },
  );
}

class FlashSaleSubtitle extends StatelessWidget {
  const FlashSaleSubtitle({
    super.key,
    required this.reveal,
    required this.slide,
    required this.cream,
    required this.scale,
  });

  final Animation<double> reveal;
  final Animation<Offset> slide;
  final Color cream;
  final double scale;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: reveal,
    child: SlideTransition(
      position: slide,
      child: Text(
        'A little luxury, for a limited time.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: cream.withValues(alpha: 0.82),
          fontSize: 9.5 * scale,
          letterSpacing: 0.35 * scale,
          height: 1.4,
        ),
      ),
    ),
  );
}
