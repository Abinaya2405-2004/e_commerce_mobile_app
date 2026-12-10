import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 2400),
  });

  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _float;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOffset;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _logoScale = CurvedAnimation(parent: _entrance, curve: Curves.easeOutBack);
    _logoOffset = Tween<double>(
      begin: 7,
      end: -7,
    ).animate(CurvedAnimation(parent: _float, curve: Curves.easeInOut));
    _navigationTimer = Timer(widget.duration, () {
      if (mounted) context.go('/home');
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _entrance.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final logoSize = AppTheme.responsiveExtent(context, 104);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.deepOlive, AppTheme.primary, AppTheme.deepOlive],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -logoSize * 0.8,
              right: -logoSize * 0.7,
              child: _GlowCircle(diameter: logoSize * 2.8),
            ),
            Positioned(
              bottom: -logoSize * 1.1,
              left: -logoSize * 0.8,
              child: _GlowCircle(diameter: logoSize * 3.2),
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(
                    AppTheme.responsiveExtent(context, 24),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: Listenable.merge([_entrance, _float]),
                        builder: (context, child) => Transform.translate(
                          offset: Offset(0, _logoOffset.value),
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: child,
                          ),
                        ),
                        child: Container(
                          width: logoSize,
                          height: logoSize,
                          decoration: BoxDecoration(
                            color: AppTheme.paper,
                            borderRadius: BorderRadius.circular(
                              logoSize * 0.32,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: logoSize * 0.3,
                                offset: Offset(0, logoSize * 0.12),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.shopping_bag_rounded,
                            color: AppTheme.primary,
                            size: logoSize * 0.52,
                          ),
                        ),
                      ),
                      SizedBox(height: logoSize * 0.35),
                      FadeTransition(
                        opacity: _entrance,
                        child: Column(
                          children: [
                            Text(
                              'Oliva',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: AppTheme.paper,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: logoSize * 0.08),
                            Text(
                              'SHOP SMART | LIVE BETTER',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppTheme.paper.withValues(alpha: 0.78),
                                letterSpacing: 2.2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: AppTheme.responsiveExtent(context, 32),
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _entrance,
                child: Text(
                  'Discover your next favorite',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.paper.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.diameter});

  final double diameter;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [
          AppTheme.secondary.withValues(alpha: 0.25),
          AppTheme.secondary.withValues(alpha: 0),
        ],
      ),
    ),
  );
}
