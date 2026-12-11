import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../data/models/shop_models.dart';

class OrderSuccessScreen extends StatefulWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final CustomerOrder order;

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen>
    with SingleTickerProviderStateMixin {
  static const _darkBackground = Color(0xFF101810);
  static const _darkCard = Color(0xFF1D2A20);
  static const _darkCardBorder = Color(0xFF40563D);
  static const _darkTitle = Color(0xFFF3F2E9);
  static const _darkBody = Color(0xFFC1CDB9);
  static const _darkSuccess = Color(0xFFA9D68E);
  static const _darkGold = Color(0xFFE7C780);

  late final AnimationController _controller;
  late final Animation<double> _circleProgress;
  late final Animation<double> _checkProgress;
  late final Animation<double> _sparkleProgress;
  late final Animation<double> _contentOpacity;
  late final Animation<Offset> _contentOffset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );
    _circleProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.52, curve: Curves.easeInOutCubic),
    );
    _checkProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 0.76, curve: Curves.easeOutCubic),
    );
    _sparkleProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.48, 0.96, curve: Curves.easeInOut),
    );
    _contentOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.74, 1, curve: Curves.easeIn),
    );
    _contentOffset =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.74, 1, curve: Curves.easeOutCubic),
          ),
        );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final iconSize = AppTheme.responsiveExtent(context, 148);
    final foreground = isDark ? _darkSuccess : theme.colorScheme.primary;
    final sparkleColor = isDark ? _darkGold : theme.colorScheme.tertiary;

    return Scaffold(
      body: SafeArea(
        child: DecoratedBox(
          decoration: isDark
              ? const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_darkBackground, Color(0xFF17231A)],
                  ),
                )
              : BoxDecoration(color: theme.scaffoldBackgroundColor),
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(AppTheme.storePagePadding),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.contentMaxWidth,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      label: 'Order success animation',
                      child: SizedBox.square(
                        dimension: iconSize,
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => CustomPaint(
                            painter: _OrderSuccessPainter(
                              circleProgress: _circleProgress.value,
                              checkProgress: _checkProgress.value,
                              sparkleProgress: _sparkleProgress.value,
                              foreground: foreground,
                              sparkleColor: sparkleColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: AppTheme.responsiveExtent(context, 20)),
                    FadeTransition(
                      opacity: _contentOpacity,
                      child: SlideTransition(
                        position: _contentOffset,
                        child: Column(
                          children: [
                            Text(
                              'Order Placed Successfully!',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: isDark
                                    ? _darkTitle
                                    : theme.colorScheme.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(
                              height: AppTheme.responsiveExtent(context, 8),
                            ),
                            Text(
                              "We've received your order and will keep you updated.",
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDark
                                    ? _darkBody
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            SizedBox(
                              height: AppTheme.responsiveExtent(context, 22),
                            ),
                            _OrderInfoCard(order: widget.order),
                            SizedBox(
                              height: AppTheme.responsiveExtent(context, 20),
                            ),
                            FilledButton.icon(
                              onPressed: () =>
                                  context.push('/orders/${widget.order.id}'),
                              icon: const Icon(Icons.receipt_long_outlined),
                              label: const Text('View Order'),
                            ),
                            SizedBox(
                              height: AppTheme.responsiveExtent(context, 8),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context.go('/home'),
                              icon: const Icon(Icons.storefront_outlined),
                              label: const Text('Continue Shopping'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderInfoCard extends StatelessWidget {
  const _OrderInfoCard({required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const darkLabel = Color(0xFFAFC0A6);
    const darkValue = Color(0xFFF0F1E9);
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: isDark ? darkLabel : theme.colorScheme.onSecondaryContainer,
    );
    final valueStyle = theme.textTheme.bodyMedium?.copyWith(
      color: isDark ? darkValue : theme.colorScheme.onSecondaryContainer,
      fontWeight: FontWeight.w600,
    );

    return Card(
      color: isDark
          ? _OrderSuccessScreenState._darkCard
          : theme.colorScheme.secondaryContainer,
      shape: isDark
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              side: const BorderSide(
                color: _OrderSuccessScreenState._darkCardBorder,
              ),
            )
          : null,
      child: Padding(
        padding: EdgeInsets.all(AppTheme.responsiveExtent(context, 16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order ID', style: labelStyle),
            SizedBox(height: AppTheme.responsiveExtent(context, 3)),
            Text(
              order.id.toString(),
              style: theme.textTheme.titleMedium?.copyWith(
                color: isDark
                    ? darkValue
                    : theme.colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: AppTheme.responsiveExtent(context, 12)),
            Row(
              children: [
                Expanded(child: Text('Order number', style: labelStyle)),
                Flexible(
                  child: Text(
                    order.orderNumber,
                    textAlign: TextAlign.end,
                    style: valueStyle,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppTheme.responsiveExtent(context, 6)),
            Row(
              children: [
                Expanded(child: Text('Payment method', style: labelStyle)),
                Flexible(
                  child: Text(
                    order.paymentMethod,
                    textAlign: TextAlign.end,
                    style: valueStyle,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppTheme.responsiveExtent(context, 6)),
            Row(
              children: [
                Expanded(child: Text('Order total', style: labelStyle)),
                Flexible(
                  child: Text(
                    '\$${order.total.toStringAsFixed(2)}',
                    style: valueStyle,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderSuccessPainter extends CustomPainter {
  const _OrderSuccessPainter({
    required this.circleProgress,
    required this.checkProgress,
    required this.sparkleProgress,
    required this.foreground,
    required this.sparkleColor,
  });

  final double circleProgress;
  final double checkProgress;
  final double sparkleProgress;
  final Color foreground;
  final Color sparkleColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.34;
    final strokeWidth = math.max(3.0, size.shortestSide * 0.035);
    final circleRect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      circleRect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = foreground.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (circleProgress > 0) {
      canvas.drawArc(
        circleRect,
        -math.pi / 2,
        math.pi * 2 * circleProgress,
        false,
        Paint()
          ..color = foreground
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = strokeWidth,
      );
    }

    if (checkProgress > 0) {
      final check = Path()
        ..moveTo(center.dx - radius * 0.34, center.dy + radius * 0.01)
        ..lineTo(center.dx - radius * 0.08, center.dy + radius * 0.27)
        ..lineTo(center.dx + radius * 0.38, center.dy - radius * 0.24);
      final metric = check.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * checkProgress),
        Paint()
          ..color = foreground
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = strokeWidth * 1.15,
      );
    }

    final sparkleOpacity = (math.sin(math.pi * sparkleProgress) * 0.78)
        .clamp(0.0, 1.0)
        .toDouble();
    if (sparkleOpacity == 0) return;

    final sparkleOffsets = [
      Offset(0, -radius * 1.22),
      Offset(radius * 0.88, -radius * 0.88),
      Offset(radius * 1.22, radius * 0.08),
      Offset(radius * 0.22, radius * 1.2),
      Offset(-radius * 1.2, radius * 0.3),
      Offset(-radius * 0.88, -radius * 0.88),
    ];
    for (var index = 0; index < sparkleOffsets.length; index++) {
      final point = center + sparkleOffsets[index];
      final sparkleSize = strokeWidth * (index.isEven ? 1.35 : 1);
      final path = Path()
        ..moveTo(point.dx, point.dy - sparkleSize)
        ..lineTo(point.dx + sparkleSize * 0.3, point.dy - sparkleSize * 0.3)
        ..lineTo(point.dx + sparkleSize, point.dy)
        ..lineTo(point.dx + sparkleSize * 0.3, point.dy + sparkleSize * 0.3)
        ..lineTo(point.dx, point.dy + sparkleSize)
        ..lineTo(point.dx - sparkleSize * 0.3, point.dy + sparkleSize * 0.3)
        ..lineTo(point.dx - sparkleSize, point.dy)
        ..lineTo(point.dx - sparkleSize * 0.3, point.dy - sparkleSize * 0.3)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = (index.isEven ? sparkleColor : foreground).withValues(
            alpha: sparkleOpacity,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OrderSuccessPainter oldDelegate) =>
      circleProgress != oldDelegate.circleProgress ||
      checkProgress != oldDelegate.checkProgress ||
      sparkleProgress != oldDelegate.sparkleProgress ||
      foreground != oldDelegate.foreground ||
      sparkleColor != oldDelegate.sparkleColor;
}
