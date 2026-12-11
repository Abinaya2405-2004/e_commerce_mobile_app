import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/assets/app_images.dart';
import '../../../core/theme/app_theme.dart';

class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key});

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  static const _promotions = [
    _Promotion(
      image: AppImages.shoppingBag,
      eyebrow: 'BIG SALE',
      title: 'THE EVERYDAY\nEDIT',
      description: 'Find something special\nfor every day.',
      discount: '40%',
    ),
    _Promotion(
      image: AppImages.fashion,
      eyebrow: 'NEW SEASON',
      title: 'CURATED\nSTYLE',
      description: 'Fresh looks for\nall your moments.',
      discount: '30%',
    ),
    _Promotion(
      image: AppImages.headphones,
      eyebrow: 'JUST FOR YOU',
      title: 'LITTLE\nUPGRADES',
      description: 'Everyday essentials,\nbeautifully chosen.',
      discount: '25%',
    ),
  ];

  final _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_controller.hasClients) return;
      final nextPage = (_currentPage + 1) % _promotions.length;
      _controller.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppTheme.responsiveExtent(context, 1);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 2.22,
          child: PageView.builder(
            controller: _controller,
            itemCount: _promotions.length,
            onPageChanged: (page) => setState(() => _currentPage = page),
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.symmetric(horizontal: 5 * scale),
              child: _PromotionCard(promotion: _promotions[index]),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: 7 * scale),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _promotions.length,
              (index) => Semantics(
                label: 'Promotion ${index + 1} of ${_promotions.length}',
                selected: index == _currentPage,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: (index == _currentPage ? 9 : 7) * scale,
                  height: 7 * scale,
                  margin: EdgeInsets.symmetric(horizontal: 3 * scale),
                  decoration: BoxDecoration(
                    color: index == _currentPage
                        ? (isDark ? colors.primary : AppTheme.deepOlive)
                        : (isDark
                                  ? colors.onSurfaceVariant
                                  : AppTheme.secondary)
                              .withValues(alpha: 0.48),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PromotionCard extends StatelessWidget {
  const _PromotionCard({required this.promotion});

  final _Promotion promotion;

  @override
  Widget build(BuildContext context) {
    final scale = AppTheme.responsiveExtent(context, 1);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardTextColor = isDark ? colors.onSurface : AppTheme.deepOlive;
    final labelBackground = isDark
        ? colors.secondaryContainer
        : AppTheme.deepOlive;
    final labelForeground = isDark
        ? colors.onSecondaryContainer
        : AppTheme.paper;
    final buttonBackground = isDark ? colors.primary : AppTheme.deepOlive;
    final buttonForeground = isDark ? colors.onPrimary : AppTheme.paper;
    return Material(
      color: isDark ? colors.surfaceContainerLow : const Color(0xFFE7E8C9),
      borderRadius: BorderRadius.circular(20 * scale),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -15 * scale,
            bottom: -27 * scale,
            child: Icon(
              Icons.eco_rounded,
              size: 130 * scale,
              color: AppTheme.secondary.withValues(alpha: 0.16),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(14 * scale),
            child: Row(
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8 * scale,
                          vertical: 3 * scale,
                        ),
                        decoration: BoxDecoration(
                          color: labelBackground,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          promotion.eyebrow,
                          style: textTheme.labelSmall?.copyWith(
                            color: labelForeground,
                            fontSize: 9 * scale,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(height: 5 * scale),
                      Text(
                        promotion.title,
                        maxLines: 2,
                        style: textTheme.titleMedium?.copyWith(
                          color: cardTextColor,
                          fontFamily: 'serif',
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w800,
                          height: 1.03,
                        ),
                      ),
                      SizedBox(height: 3 * scale),
                      Text(
                        promotion.description,
                        maxLines: 2,
                        style: textTheme.bodySmall?.copyWith(
                          color: cardTextColor,
                          fontSize: 10 * scale,
                          height: 1.12,
                        ),
                      ),
                      SizedBox(height: 6 * scale),
                      TextButton(
                        onPressed: () => context.push('/categories'),
                        style: TextButton.styleFrom(
                          foregroundColor: buttonForeground,
                          backgroundColor: buttonBackground,
                          minimumSize: Size.zero,
                          padding: EdgeInsets.symmetric(
                            horizontal: 10 * scale,
                            vertical: 5 * scale,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: const StadiumBorder(),
                          textStyle: textTheme.labelSmall?.copyWith(
                            fontSize: 9 * scale,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Explore Now  →'),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 5 * scale),
                Expanded(
                  flex: 4,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 96 * scale,
                        height: 96 * scale,
                        decoration: BoxDecoration(
                          color: isDark
                              ? colors.surfaceContainerHighest
                              : AppTheme.paper.withValues(alpha: 0.55),
                          shape: BoxShape.circle,
                        ),
                      ),
                      ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          isDark ? colors.primary : AppTheme.deepOlive,
                          BlendMode.srcIn,
                        ),
                        child: Image.asset(
                          promotion.image,
                          fit: BoxFit.contain,
                          width: 92 * scale,
                          height: 92 * scale,
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 52 * scale,
                          height: 52 * scale,
                          decoration: BoxDecoration(
                            color: isDark ? colors.primary : AppTheme.deepOlive,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              'UP TO\n${promotion.discount}\nOFF',
                              textAlign: TextAlign.center,
                              style: textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? colors.onPrimary
                                    : AppTheme.paper,
                                fontSize: 8 * scale,
                                height: 1.05,
                                fontWeight: FontWeight.w600,
                              ),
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
        ],
      ),
    );
  }
}

class _Promotion {
  const _Promotion({
    required this.image,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.discount,
  });

  final String image;
  final String eyebrow;
  final String title;
  final String description;
  final String discount;
}
