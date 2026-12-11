import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import 'flash_sale_content.dart';
import 'flash_sale_countdown.dart';
import 'flash_sale_effects.dart';

class FlashSaleBanner extends StatefulWidget {
  const FlashSaleBanner({super.key});

  @override
  State<FlashSaleBanner> createState() => _FlashSaleBannerState();
}

class _FlashSaleBannerState extends State<FlashSaleBanner>
    with TickerProviderStateMixin {
  static const _saleDuration = Duration(
    days: 2,
    hours: 12,
    minutes: 45,
    seconds: 30,
  );
  static const _showcaseDuration = Duration(seconds: 12);
  static const _darkOlive = Color(0xFF1E2819);
  static const _forest = Color(0xFF30432D);
  static const _cream = Color(0xFFFAF5E9);
  static const _champagne = Color(0xFFE6C77E);
  static const _brightGold = Color(0xFFFFE6A6);

  late final AnimationController _showcaseController;
  late final AnimationController _ambientController;
  late final Listenable _animations;
  late final Animation<double> _subtitleReveal;
  late final Animation<Offset> _subtitleSlide;
  late final Animation<double> _countdownReveal;
  late final Animation<Offset> _countdownSlide;

  // Countdown uses a ValueNotifier so only the ticker sub-widget rebuilds,
  // not the entire banner, every second.
  final _remainingNotifier = ValueNotifier<Duration>(_saleDuration);
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _showcaseController = AnimationController(
      vsync: this,
      duration: _showcaseDuration,
    )..forward();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
    _animations = Listenable.merge([_showcaseController, _ambientController]);
    _subtitleReveal = CurvedAnimation(
      parent: _showcaseController,
      curve: const Interval(0.31, 0.47, curve: Curves.easeOutCubic),
    );
    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(_subtitleReveal);
    _countdownReveal = CurvedAnimation(
      parent: _showcaseController,
      curve: const Interval(0.4, 0.6, curve: Curves.easeOutCubic),
    );
    _countdownSlide =
        Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _showcaseController,
            curve: const Interval(0.4, 0.6, curve: Curves.easeOutBack),
          ),
        );
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingNotifier.value.inSeconds <= 0) return;
      _remainingNotifier.value =
          _remainingNotifier.value - const Duration(seconds: 1);
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _remainingNotifier.dispose();
    _ambientController.dispose();
    _showcaseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final availableWidth = constraints.maxWidth.isFinite
          ? constraints.maxWidth
          : MediaQuery.sizeOf(context).width;
      final width = math.min(availableWidth, 380.0);
      return Center(
        child: SizedBox(
          width: width,
          child: RepaintBoundary(
            child: AspectRatio(
              aspectRatio: 1.5,
              child: AnimatedBuilder(
                animation: _showcaseController,
                child: AnimatedBuilder(
                  animation: _ambientController,
                  child: _buildBanner(context),
                  builder: (context, child) {
                    final float = math.sin(
                      _ambientController.value * math.pi * 2,
                    );
                    return Transform.scale(
                      scale: 1 + float * 0.003,
                      child: child,
                    );
                  },
                ),
                builder: (context, child) {
                  final progress = _showcaseController.value;
                  final entrance = Curves.easeOutBack.transform(
                    (progress / 0.18).clamp(0.0, 1.0),
                  );
                  final introOpacity = Curves.easeOut.transform(
                    (progress / 0.09).clamp(0.0, 1.0),
                  );
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateX((1 - entrance) * 0.035)
                      ..rotateY((1 - entrance) * -0.07)
                      ..rotateZ((1 - entrance) * -0.018)
                      ..scaleByDouble(
                        0.76 + entrance * 0.24,
                        0.76 + entrance * 0.24,
                        0.76 + entrance * 0.24,
                        1,
                      ),
                    child: Opacity(
                      opacity: introOpacity.clamp(0.0, 1.0).toDouble(),
                      child: child,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _buildBanner(BuildContext context) {
    final scale = AppTheme.responsiveExtent(context, 1);

    final content = ClipRRect(
      borderRadius: BorderRadius.circular(27 * scale),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_darkOlive, _forest, _darkOlive],
                stops: [0, 0.56, 1],
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -80,
            child: FlashSaleGlowOrb(
              size: 250 * scale,
              opacity: 0.18,
              color: _champagne,
            ),
          ),
          Positioned(
            left: -100,
            bottom: 40,
            child: FlashSaleGlowOrb(
              size: 230 * scale,
              opacity: 0.12,
              color: _champagne,
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: FlashSaleParticlesPainter(
                ambientController: _ambientController,
                showcaseController: _showcaseController,
                gold: _champagne,
                brightGold: _brightGold,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16 * scale,
              vertical: 10 * scale,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FlashSaleBrandRow(
                  scale: scale,
                  cream: _cream,
                  champagne: _champagne,
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FlashSaleHeading(
                      scale: scale,
                      ambientController: _ambientController,
                      showcaseController: _showcaseController,
                      cream: _cream,
                      champagne: _champagne,
                      brightGold: _brightGold,
                    ),
                    SizedBox(height: 3 * scale),
                    FlashSaleSubtitle(
                      reveal: _subtitleReveal,
                      slide: _subtitleSlide,
                      cream: _cream,
                      scale: scale,
                    ),
                  ],
                ),
                // ValueListenableBuilder rebuilds ONLY the countdown row every second.
                ValueListenableBuilder<Duration>(
                  valueListenable: _remainingNotifier,
                  builder: (context, remaining, _) {
                    final countdown = [
                      FlashSaleCountdownUnit('DAYS', remaining.inDays),
                      FlashSaleCountdownUnit('HOURS', remaining.inHours % 24),
                      FlashSaleCountdownUnit(
                        'MINUTES',
                        remaining.inMinutes % 60,
                      ),
                      FlashSaleCountdownUnit(
                        'SECONDS',
                        remaining.inSeconds % 60,
                      ),
                    ];
                    return _countdownSection(
                      countdown: countdown,
                      scale: scale,
                    );
                  },
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => context.push('/categories'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _champagne,
                      foregroundColor: _darkOlive,
                      minimumSize: Size.fromHeight(36 * scale),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.symmetric(
                        horizontal: 14 * scale,
                        vertical: 5 * scale,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16 * scale),
                      ),
                      textStyle: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    icon: Icon(Icons.arrow_forward_rounded, size: 18 * scale),
                    label: const Text('Shop the sale'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return AnimatedBuilder(
      animation: _animations,
      child: content,
      builder: (context, child) {
        final ambient = _ambientController.value;
        final finalSparkle = _finalSparkleProgress;
        final glow = 0.35 + (0.18 * (1 + math.sin(ambient * math.pi * 2)));
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28 * scale),
            border: Border.all(
              color: _champagne.withValues(alpha: 0.62 + finalSparkle * 0.2),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: _champagne.withValues(alpha: glow + finalSparkle * 0.18),
                blurRadius: 28 + finalSparkle * 12,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.32),
                blurRadius: 32,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }

  double get _finalSparkleProgress => math.sin(
    math.pi * ((_showcaseController.value - 0.82) / 0.18).clamp(0.0, 1.0),
  );

  Widget _countdownSection({
    required List<FlashSaleCountdownUnit> countdown,
    required double scale,
  }) => FadeTransition(
    opacity: _countdownReveal,
    child: SlideTransition(
      position: _countdownSlide,
      child: Column(
        children: [
          Text(
            'YOUR OFFER ENDS IN',
            style: TextStyle(
              color: _cream.withValues(alpha: 0.72),
              fontSize: 7 * scale,
              fontWeight: FontWeight.w700,
              letterSpacing: 2 * scale,
            ),
          ),
          SizedBox(height: 4 * scale),
          Row(
            children: [
              for (var index = 0; index < countdown.length; index++)
                Expanded(
                  child: FlashSaleCountdownTile(
                    unit: countdown[index],
                    index: index,
                    gold: _champagne,
                    cream: _cream,
                    scale: scale,
                    ambientController: _ambientController,
                    showcaseController: _showcaseController,
                    backgroundColor: _darkOlive,
                    numberColor: _brightGold,
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
