import 'dart:math' as math;

import 'package:flutter/material.dart';

class FlashSaleCountdownUnit {
  const FlashSaleCountdownUnit(this.label, this.value);

  final String label;
  final int value;
}

class FlashSaleCountdownTile extends StatelessWidget {
  const FlashSaleCountdownTile({
    super.key,
    required this.unit,
    required this.index,
    required this.gold,
    required this.cream,
    required this.scale,
    required this.ambientController,
    required this.showcaseController,
    required this.backgroundColor,
    required this.numberColor,
  });

  final FlashSaleCountdownUnit unit;
  final int index;
  final Color gold;
  final Color cream;
  final double scale;
  final AnimationController ambientController;
  final AnimationController showcaseController;
  final Color backgroundColor;
  final Color numberColor;

  @override
  Widget build(BuildContext context) {
    final value = unit.value.toString().padLeft(2, '0');
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 3 * scale),
      child: AnimatedBuilder(
        animation: Listenable.merge([ambientController, showcaseController]),
        builder: (context, _) {
          final ambient = ambientController.value;
          final phase = ambient * math.pi * 2 + index * 0.8;
          final pulse = 0.5 + 0.5 * math.sin(phase);
          final shimmerPhase = (ambient + index * 0.19) % 1;
          final finalSparkle = math.sin(
            math.pi *
                ((showcaseController.value - 0.82) / 0.18).clamp(0.0, 1.0),
          );
          final depth = math.sin(phase) * 0.018;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.002)
              ..rotateX(depth)
              ..scaleByDouble(
                1 + pulse * 0.012,
                1 + pulse * 0.012,
                1 + pulse * 0.012,
                1,
              ),
            child: Container(
              height: 50 * scale,
              decoration: BoxDecoration(
                color: backgroundColor.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(14 * scale),
                border: Border.all(
                  color: gold.withValues(alpha: 0.52 + pulse * 0.32),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: gold.withValues(
                      alpha: 0.1 + pulse * 0.16 + finalSparkle * 0.1,
                    ),
                    blurRadius: 6 + pulse * 9 + finalSparkle * 5,
                    spreadRadius: 0.5,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.24),
                    blurRadius: 8,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ShaderMask(
                    blendMode: BlendMode.srcATop,
                    shaderCallback: (bounds) => LinearGradient(
                      begin: Alignment(-1 + shimmerPhase * 2, 0),
                      end: Alignment(1 + shimmerPhase * 2, 0),
                      colors: [
                        Colors.transparent,
                        gold.withValues(alpha: 0.2),
                        Colors.transparent,
                      ],
                      stops: const [0.35, 0.5, 0.65],
                    ).createShader(bounds),
                    child: ColoredBox(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2 * scale,
                      vertical: 3 * scale,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            unit.label,
                            maxLines: 1,
                            style: TextStyle(
                              color: cream.withValues(alpha: 0.72),
                              fontSize: 7.5 * scale,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5 * scale,
                            ),
                          ),
                        ),
                        SizedBox(height: 2 * scale),
                        SizedBox(
                          height: 22 * scale,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 430),
                            switchInCurve: Curves.easeOutBack,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animation) =>
                                AnimatedBuilder(
                                  animation: animation,
                                  child: child,
                                  builder: (context, child) {
                                    final progress = animation.value;
                                    return Opacity(
                                      opacity: progress
                                          .clamp(0.0, 1.0)
                                          .toDouble(),
                                      child: Transform(
                                        alignment: Alignment.center,
                                        transform: Matrix4.identity()
                                          ..setEntry(3, 2, 0.002)
                                          ..rotateX(
                                            (1 - progress) * math.pi * 0.42,
                                          )
                                          ..scaleByDouble(
                                            0.88 + progress * 0.12,
                                            0.88 + progress * 0.12,
                                            0.88 + progress * 0.12,
                                            1,
                                          ),
                                        child: child,
                                      ),
                                    );
                                  },
                                ),
                            child: Text(
                              value,
                              key: ValueKey(value),
                              style: TextStyle(
                                color: numberColor,
                                fontSize: 20 * scale,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                                shadows: [
                                  Shadow(
                                    color: gold.withValues(alpha: 0.44),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
