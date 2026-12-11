import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../blocs/shop/shop_bloc.dart';
import '../blocs/shop/shop_state.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  late final List<int> _branchHistory;
  late final AnimationController _navigationAnimation;
  late final Animation<double> _navigationFade;
  late final Animation<Offset> _navigationSlide;

  @override
  void initState() {
    super.initState();
    _branchHistory = [widget.navigationShell.currentIndex];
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

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _recordBranch(widget.navigationShell.currentIndex);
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

  void _selectBranch(int index) {
    if (index == widget.navigationShell.currentIndex) return;
    _recordBranch(index);
    widget.navigationShell.goBranch(index);
  }

  void _recordBranch(int index) {
    if (_branchHistory.last == index) return;
    _branchHistory
      ..remove(index)
      ..add(index);
  }

  void _handleBack(bool didPop) {
    if (didPop) return;

    final currentIndex = widget.navigationShell.currentIndex;
    while (_branchHistory.length > 1) {
      _branchHistory.removeLast();
      final previousIndex = _branchHistory.last;
      if (previousIndex != currentIndex) {
        widget.navigationShell.goBranch(previousIndex);
        return;
      }
    }

    if (currentIndex != 0) {
      _branchHistory
        ..clear()
        ..add(0);
      widget.navigationShell.goBranch(0);
      return;
    }

    _confirmExit();
  }

  Future<void> _confirmExit() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Exit app?'),
        content: const Text('Do you want to exit the app?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    if (shouldExit == true) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: router.routerDelegate,
      builder: (context, _) => PopScope<Object?>(
        canPop: router.canPop(),
        onPopInvokedWithResult: (didPop, _) => _handleBack(didPop),
        child: Scaffold(
          body: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: widget.navigationShell,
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
                      color: isDark
                          ? theme.colorScheme.surfaceContainerHigh
                          : AppTheme.deepOlive,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(AppTheme.cardRadius),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: AppTheme.responsiveExtent(context, 14),
                          offset: Offset(
                            0,
                            -AppTheme.responsiveExtent(context, 3),
                          ),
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
                              selected:
                                  widget.navigationShell.currentIndex == 0,
                              label: 'Home',
                              icon: Icons.home_outlined,
                              activeIcon: Icons.home_rounded,
                            ),
                            _destination(
                              context,
                              index: 1,
                              selected:
                                  widget.navigationShell.currentIndex == 1,
                              label: 'Categories',
                              icon: Icons.grid_view_outlined,
                              activeIcon: Icons.grid_view_rounded,
                            ),
                            _destination(
                              context,
                              index: 2,
                              selected:
                                  widget.navigationShell.currentIndex == 2,
                              label: 'Wishlist',
                              icon: Icons.favorite_border_rounded,
                              activeIcon: Icons.favorite_rounded,
                              hasBadge: state.wishlistIds.isNotEmpty,
                            ),
                            _destination(
                              context,
                              index: 3,
                              selected:
                                  widget.navigationShell.currentIndex == 3,
                              label: 'Cart',
                              icon: Icons.shopping_bag_outlined,
                              activeIcon: Icons.shopping_bag_rounded,
                              badgeCount: state.cartCount,
                            ),
                            _destination(
                              context,
                              index: 4,
                              selected:
                                  widget.navigationShell.currentIndex == 4,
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
    final isDark = theme.brightness == Brightness.dark;
    final iconColor = selected
        ? (isDark ? theme.colorScheme.primary : AppTheme.paper)
        : (isDark ? theme.colorScheme.onSurfaceVariant : AppTheme.paper)
              .withValues(alpha: 0.88);
    final iconWidget = Icon(
      selected ? activeIcon : icon,
      size: AppTheme.responsiveExtent(context, 22),
      color: iconColor,
    );
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        onTap: () => _selectBranch(index),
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
                      ? (isDark
                            ? theme.colorScheme.primaryContainer
                            : AppTheme.secondary.withValues(alpha: 0.3))
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: selected
                      ? Border.all(
                          color: isDark
                              ? theme.colorScheme.primary
                              : AppTheme.accent.withValues(alpha: 0.72),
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
