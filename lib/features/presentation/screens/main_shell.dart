import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../blocs/shop/shop_bloc.dart';
import '../blocs/shop/shop_state.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  static const _routes = [
    '/home',
    '/categories',
    '/wishlist',
    '/cart',
    '/profile',
  ];

  late final AnimationController _navigationAnimation;
  late final Animation<double> _navigationFade;
  late final Animation<Offset> _navigationSlide;

  @override
  void initState() {
    super.initState();
    _navigationAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1,
    );
    _navigationFade = CurvedAnimation(
      parent: _navigationAnimation,
      curve: const Interval(0, 0.85, curve: Curves.easeOut),
    );
    _navigationSlide =
        Tween<Offset>(begin: const Offset(0, 0.45), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _navigationAnimation,
            curve: Curves.easeOutCubic,
          ),
        );
  }

  @override
  void dispose() {
    _navigationAnimation.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    if (notification is ScrollUpdateNotification &&
        notification.scrollDelta != null) {
      if (notification.metrics.pixels <= notification.metrics.minScrollExtent) {
        _showNavigation();
      } else if (notification.scrollDelta! > 0) {
        _hideNavigation();
      } else if (notification.scrollDelta! < 0) {
        _showNavigation();
      }
    } else if (notification.metrics.pixels <=
        notification.metrics.minScrollExtent) {
      _showNavigation();
    } else if (notification is UserScrollNotification) {
      switch (notification.direction) {
        case ScrollDirection.reverse:
          _hideNavigation();
        case ScrollDirection.forward:
          _showNavigation();
        case ScrollDirection.idle:
          break;
      }
    }
    return false;
  }

  void _hideNavigation() {
    if (_navigationAnimation.status != AnimationStatus.dismissed) {
      _navigationAnimation.reverse();
    }
  }

  void _showNavigation() {
    if (_navigationAnimation.status != AnimationStatus.completed) {
      _navigationAnimation.forward();
    }
  }

  int _locationIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/categories')) return 1;
    if (location.startsWith('/wishlist')) return 2;
    if (location.startsWith('/cart')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final index = _locationIndex(context);
    return Scaffold(
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: widget.child,
      ),
      bottomNavigationBar: SizeTransition(
        sizeFactor: _navigationAnimation,
        axisAlignment: 1,
        child: FadeTransition(
          opacity: _navigationFade,
          child: SlideTransition(
            position: _navigationSlide,
            child: BlocBuilder<ShopBloc, ShopState>(
              builder: (context, state) => Container(
                decoration: BoxDecoration(
                  color: AppTheme.deepOlive,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppTheme.cardRadius),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: AppTheme.responsiveExtent(context, 14),
                      offset: Offset(0, -AppTheme.responsiveExtent(context, 3)),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppTheme.responsiveExtent(context, 6),
                      vertical: AppTheme.responsiveExtent(context, 5),
                    ),
                    child: Row(
                      children: [
                        _destination(
                          context,
                          index: 0,
                          selected: index == 0,
                          label: 'Home',
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home_rounded,
                        ),
                        _destination(
                          context,
                          index: 1,
                          selected: index == 1,
                          label: 'Categories',
                          icon: Icons.grid_view_outlined,
                          activeIcon: Icons.grid_view_rounded,
                        ),
                        _destination(
                          context,
                          index: 2,
                          selected: index == 2,
                          label: 'Wishlist',
                          icon: Icons.favorite_border_rounded,
                          activeIcon: Icons.favorite_rounded,
                          hasBadge: state.wishlistIds.isNotEmpty,
                        ),
                        _destination(
                          context,
                          index: 3,
                          selected: index == 3,
                          label: 'Cart',
                          icon: Icons.shopping_bag_outlined,
                          activeIcon: Icons.shopping_bag_rounded,
                          badgeCount: state.cartCount,
                        ),
                        _destination(
                          context,
                          index: 4,
                          selected: index == 4,
                          label: 'Profile',
                          icon: Icons.person_outline_rounded,
                          activeIcon: Icons.person_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _destination(
    BuildContext context, {
    required int index,
    required bool selected,
    required String label,
    required IconData icon,
    required IconData activeIcon,
    int badgeCount = 0,
    bool hasBadge = false,
  }) {
    final theme = Theme.of(context);
    final iconColor = selected
        ? AppTheme.paper
        : AppTheme.paper.withValues(alpha: 0.72);
    final iconWidget = Icon(
      selected ? activeIcon : icon,
      size: AppTheme.responsiveExtent(context, 22),
      color: iconColor,
    );
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        onTap: () => context.go(_routes[index]),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: AppTheme.responsiveExtent(context, 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                width: AppTheme.responsiveExtent(context, 36),
                height: AppTheme.responsiveExtent(context, 32),
                decoration: BoxDecoration(
                  color: selected
                      ? AppTheme.secondary.withValues(alpha: 0.3)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: selected
                      ? Border.all(
                          color: AppTheme.accent.withValues(alpha: 0.72),
                        )
                      : null,
                ),
                child: Center(
                  child: Badge(
                    isLabelVisible: badgeCount > 0 || hasBadge,
                    label: badgeCount > 0 ? Text('$badgeCount') : null,
                    child: iconWidget,
                  ),
                ),
              ),
              SizedBox(height: AppTheme.responsiveExtent(context, 2)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: iconColor,
                    fontSize: AppTheme.responsiveFontSize(context, 10),
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
