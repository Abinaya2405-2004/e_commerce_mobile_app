import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../blocs/products/products_bloc.dart';
import '../../blocs/products/products_event.dart';
import '../../blocs/shop/shop_bloc.dart';
import '../../blocs/shop/shop_state.dart';

class HomeStoreHeader extends StatelessWidget {
  const HomeStoreHeader({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => Container(
    color: AppTheme.deepOlive,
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
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.paper,
                          fontFamily: 'serif',
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                          fontSize: AppTheme.responsiveFontSize(context, 24),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Notifications',
                      onPressed: () {},
                      color: AppTheme.paper,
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
                        color: AppTheme.paper,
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
                          'Hello${name.isEmpty ? '' : ', $name'}. 👋',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: AppTheme.paper,
                                fontSize: AppTheme.responsiveFontSize(
                                  context,
                                  17,
                                ),
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        SizedBox(height: AppTheme.responsiveExtent(context, 2)),
                        Text(
                          'Discover your next favourite thing.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppTheme.paper.withValues(alpha: 0.9),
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
                _SearchField(controller: controller),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppTheme.responsiveExtent(context, 46),
    child: Material(
      color: const Color(0xFFF7F1DE),
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppTheme.deepOlive,
          fontSize: AppTheme.responsiveFontSize(context, 14),
        ),
        decoration: InputDecoration(
          hintText: 'Search for products...',
          hintStyle: TextStyle(
            color: AppTheme.deepOlive.withValues(alpha: 0.72),
            fontSize: AppTheme.responsiveFontSize(context, 14),
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppTheme.deepOlive,
          ),
          suffixIcon: IconButton(
            tooltip: 'Browse categories',
            onPressed: () => context.push('/categories'),
            icon: const Icon(Icons.tune_rounded, color: AppTheme.deepOlive),
          ),
          isDense: true,
          filled: false,
          contentPadding: EdgeInsets.zero,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
        onChanged: (value) {
          context.read<ProductsBloc>().add(ProductSearchChanged(value));
        },
      ),
    ),
  );
}
