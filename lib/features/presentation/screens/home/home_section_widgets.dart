import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/assets/app_images.dart';
import '../../../../core/theme/app_theme.dart';

class HomeSectionHeading extends StatelessWidget {
  const HomeSectionHeading({
    super.key,
    required this.title,
    this.icon,
    this.actionLabel = 'See all',
    this.action,
  });

  final String title;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark
        ? theme.colorScheme.onSurface
        : AppTheme.deepOlive;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppTheme.storePagePadding,
        AppTheme.responsiveExtent(context, 13),
        AppTheme.storePagePadding,
        AppTheme.responsiveExtent(context, 7),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: AppTheme.responsiveExtent(context, 18),
              color: isDark ? theme.colorScheme.primary : AppTheme.primary,
            ),
            SizedBox(width: AppTheme.responsiveExtent(context, 5)),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                color: headingColor,
                fontSize: AppTheme.responsiveFontSize(context, 14),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (action != null && actionLabel != null)
            TextButton(
              onPressed: action,
              style: TextButton.styleFrom(
                foregroundColor: headingColor,
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: theme.textTheme.labelSmall?.copyWith(
                  fontSize: AppTheme.responsiveFontSize(context, 10),
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Row(
                children: [
                  Text(actionLabel!),
                  SizedBox(width: AppTheme.responsiveExtent(context, 2)),
                  const Icon(Icons.arrow_forward_rounded, size: 14),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HomeWelcomeOffer extends StatelessWidget {
  const HomeWelcomeOffer({super.key});

  @override
  Widget build(BuildContext context) => Container(
    height: AppTheme.responsiveExtent(context, 76),
    decoration: BoxDecoration(
      color: AppTheme.primary,
      borderRadius: BorderRadius.circular(17),
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        Positioned(
          right: -12,
          top: -25,
          child: Icon(
            Icons.eco_rounded,
            size: AppTheme.responsiveExtent(context, 100),
            color: AppTheme.paper.withValues(alpha: 0.14),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppTheme.responsiveExtent(context, 11),
          ),
          child: Row(
            children: [
              ColorFiltered(
                colorFilter: const ColorFilter.mode(
                  AppTheme.accent,
                  BlendMode.srcIn,
                ),
                child: Image.asset(
                  AppImages.shoppingBag,
                  width: AppTheme.responsiveExtent(context, 42),
                  height: AppTheme.responsiveExtent(context, 42),
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: AppTheme.responsiveExtent(context, 9)),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Offer',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.paper.withValues(alpha: 0.82),
                        fontSize: AppTheme.responsiveFontSize(context, 10),
                      ),
                    ),
                    Text(
                      'Get Flat 10% OFF',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppTheme.paper,
                        fontSize: AppTheme.responsiveFontSize(context, 13),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'on your first order',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.paper.withValues(alpha: 0.82),
                        fontSize: AppTheme.responsiveFontSize(context, 9),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => context.push('/categories'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.deepOlive,
                  backgroundColor: const Color(0xFFF3E6B8),
                  minimumSize: Size.zero,
                  padding: EdgeInsets.symmetric(
                    horizontal: AppTheme.responsiveExtent(context, 10),
                    vertical: AppTheme.responsiveExtent(context, 7),
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: const StadiumBorder(),
                  textStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: AppTheme.responsiveFontSize(context, 9),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Claim Now  →'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
