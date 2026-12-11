import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../blocs/shop/shop_bloc.dart';
import '../../blocs/shop/shop_state.dart';

class HomeStoreHeader extends StatelessWidget {
  const HomeStoreHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final headerColor = isDark ? colors.surface : AppTheme.deepOlive;
    final headerTextColor = isDark ? colors.onSurface : AppTheme.paper;
    return Container(
      color: headerColor,
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: 42,
            child: Icon(
              Icons.eco_rounded,
              size: AppTheme.responsiveExtent(context, 120),
              color: AppTheme.secondary.withValues(alpha: 0.22),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppTheme.storePagePadding,
                AppTheme.responsiveExtent(context, 7),
                AppTheme.storePagePadding,
                AppTheme.responsiveExtent(context, 12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.eco_rounded,
                        size: AppTheme.responsiveExtent(context, 38),
                        color: AppTheme.secondary,
                      ),
                      SizedBox(width: AppTheme.responsiveExtent(context, 6)),
                      Expanded(
                        child: Text(
                          'EverStyle',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: headerTextColor,
                                fontFamily: 'serif',
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w500,
                                fontSize: AppTheme.responsiveFontSize(
                                  context,
                                  24,
                                ),
                              ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Notifications',
                        onPressed: () {},
                        color: headerTextColor,
                        constraints: const BoxConstraints.tightFor(
                          width: 40,
                          height: 40,
                        ),
                        padding: EdgeInsets.zero,
                        iconSize: 21,
                        icon: const Badge(
                          label: Text('2'),
                          child: Icon(Icons.notifications_none_rounded),
                        ),
                      ),
                      BlocBuilder<ShopBloc, ShopState>(
                        buildWhen: (prev, curr) =>
                            prev.cartCount != curr.cartCount,
                        builder: (context, state) => IconButton(
                          tooltip: 'Shopping cart',
                          onPressed: () => context.push('/cart'),
                          color: headerTextColor,
                          constraints: const BoxConstraints.tightFor(
                            width: 40,
                            height: 40,
                          ),
                          padding: EdgeInsets.zero,
                          iconSize: 21,
                          icon: Badge(
                            isLabelVisible: state.cartCount > 0,
                            label: Text('${state.cartCount}'),
                            child: const Icon(Icons.shopping_cart_outlined),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppTheme.responsiveExtent(context, 9)),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      final name = state.name.trim().split(' ').first;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hey${name.isEmpty ? '' : ', $name'} !!!!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: headerTextColor,
                                  fontSize: AppTheme.responsiveFontSize(
                                    context,
                                    17,
                                  ),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          SizedBox(
                            height: AppTheme.responsiveExtent(context, 2),
                          ),
                          Text(
                            'Discover your next favourite thing.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: headerTextColor.withValues(alpha: 0.9),
                                  fontSize: AppTheme.responsiveFontSize(
                                    context,
                                    12,
                                  ),
                                ),
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: AppTheme.responsiveExtent(context, 11)),
                  _SearchField(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final fieldColor = isDark
        ? colors.surfaceContainerHighest
        : const Color(0xFFF7F1DE);
    final fieldTextColor = isDark ? colors.onSurface : AppTheme.deepOlive;

    // Tapping anywhere on the field navigates to the dedicated search screen.
    return SizedBox(
      height: AppTheme.responsiveExtent(context, 46),
      child: Material(
        color: fieldColor,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => context.push('/search'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.search_rounded, color: fieldTextColor),
                ),
                Expanded(
                  child: Text(
                    'Search for products...',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: fieldTextColor.withValues(alpha: 0.78),
                      fontSize: AppTheme.responsiveFontSize(context, 14),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Browse categories',
                  onPressed: () => context.push('/categories'),
                  icon: Icon(Icons.tune_rounded, color: fieldTextColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
