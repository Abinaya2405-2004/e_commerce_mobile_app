import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/assets/app_images.dart';
import '../../../../core/theme/app_theme.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../blocs/products/products_bloc.dart';
import '../../blocs/products/products_event.dart';
import '../../blocs/products/products_state.dart';
import '../../blocs/shop/shop_bloc.dart';
import '../../blocs/shop/shop_state.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_grid.dart';
import '../../widgets/promo_carousel.dart';

const _fallbackCategories = [
  'electronics',
  'jewelery',
  "men's clothing",
  "women's clothing",
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refreshProducts(BuildContext context) {
    final bloc = context.read<ProductsBloc>();
    final completed = bloc.stream.firstWhere(
      (state) =>
          state is ProductsFailure ||
          state is ProductsLoaded && !state.isRefreshing,
    );
    bloc.add(const ProductsFetched(forceRefresh: true));
    return completed.then((_) {});
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: AppTheme.deepOlive,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: AppTheme.paper,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppTheme.storeContentMaxWidth,
          ),
          child: RefreshIndicator(
            onRefresh: () => _refreshProducts(context),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _StoreHeader(controller: _search)),
                // SizedBox(height: AppTheme.responsiveExtent(context, 11)),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: AppTheme.responsiveExtent(context, 11),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppTheme.responsiveExtent(context, 3),
                    ),
                    child: const PromoCarousel(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _SectionHeading(
                    title: 'Shop by Category',
                    icon: Icons.eco_rounded,
                    action: () => context.push('/categories'),
                  ),
                ),
                // Category rail only needs ProductsBloc.categories — isolated.
                SliverToBoxAdapter(
                  child: BlocBuilder<ProductsBloc, ProductsState>(
                    buildWhen: (prev, curr) =>
                        prev.categories != curr.categories,
                    builder: (context, state) => _CategoryRail(
                      categories: state.categories.isEmpty
                          ? _fallbackCategories
                          : state.categories,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _SectionHeading(
                    title: 'Trending Now',
                    icon: Icons.local_fire_department_rounded,
                    action: () => context.push('/categories'),
                  ),
                ),
                // Horizontal product carousel.
                SliverToBoxAdapter(
                  child: BlocBuilder<ProductsBloc, ProductsState>(
                    buildWhen: (prev, curr) => prev.products != curr.products,
                    builder: (context, state) {
                      if (state.products.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final width = (constraints.maxWidth * 0.58)
                              .clamp(145, AppTheme.productGridMaxWidth)
                              .toDouble();
                          final height = (constraints.maxWidth * 0.64)
                              .clamp(175, AppTheme.productCarouselMaxHeight)
                              .toDouble();
                          return SizedBox(
                            height: height,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.symmetric(
                                horizontal: AppTheme.storePagePadding,
                              ),
                              itemCount: state.products.length,
                              separatorBuilder: (_, _) => SizedBox(
                                width: AppTheme.responsiveExtent(context, 8),
                              ),
                              itemBuilder: (_, index) => ProductCard(
                                product: state.products[index],
                                width: width,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppTheme.storePagePadding,
                      AppTheme.responsiveExtent(context, 8),
                      AppTheme.storePagePadding,
                      0,
                    ),
                    child: const _WelcomeOffer(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _SectionHeading(
                    title: 'Explore the collection',
                    actionLabel: 'See all',
                    action: () => context.push('/categories'),
                  ),
                ),
                // Refresh progress bar — only rebuilds when isRefreshing changes.
                BlocSelector<ProductsBloc, ProductsState, bool>(
                  selector: (state) =>
                      state is ProductsLoaded && state.isRefreshing,
                  builder: (context, isRefreshing) => isRefreshing
                      ? const SliverToBoxAdapter(
                          child: LinearProgressIndicator(minHeight: 2),
                        )
                      : const SliverToBoxAdapter(child: SizedBox.shrink()),
                ),
                // Refresh error message — only rebuilds when error text changes.
                BlocSelector<ProductsBloc, ProductsState, String?>(
                  selector: (state) =>
                      state is ProductsLoaded ? state.refreshError : null,
                  builder: (context, error) => error != null
                      ? SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppTheme.storePagePadding,
                            ),
                            child: Text(
                              error,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                            ),
                          ),
                        )
                      : const SliverToBoxAdapter(child: SizedBox.shrink()),
                ),
                // Main product grid / loading / empty states.
                BlocBuilder<ProductsBloc, ProductsState>(
                  builder: (context, state) {
                    if ((state is ProductsInitial ||
                            state is ProductsLoading) &&
                        state.products.isEmpty) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (state is ProductsFailure && state.products.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(AppTheme.storePagePadding),
                            child: Text(
                              state.message,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    }
                    if (state.products.isEmpty) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text('No products found')),
                      );
                    }
                    return ProductGridSliver(
                      products: state.products,
                      padding: EdgeInsets.symmetric(
                        horizontal: AppTheme.storePagePadding,
                      ),
                    );
                  },
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: AppTheme.responsiveExtent(context, 28),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _StoreHeader extends StatelessWidget {
  const _StoreHeader({required this.controller});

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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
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
              color: AppTheme.primary,
            ),
            SizedBox(width: AppTheme.responsiveExtent(context, 5)),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                color: AppTheme.deepOlive,
                fontSize: AppTheme.responsiveFontSize(context, 14),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (action != null && actionLabel != null)
            TextButton(
              onPressed: action,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.deepOlive,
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

class _CategoryRail extends StatelessWidget {
  const _CategoryRail({required this.categories});

  final List<String> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox(height: 8);
    return SizedBox(
      height: AppTheme.responsiveExtent(context, 74),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppTheme.storePagePadding),
        itemCount: categories.length,
        separatorBuilder: (_, _) =>
            SizedBox(width: AppTheme.responsiveExtent(context, 7)),
        itemBuilder: (context, index) {
          final category = categories[index];
          final asset = _categoryAsset(category);
          return SizedBox(
            width: AppTheme.responsiveExtent(context, 66),
            child: Material(
              color: const Color(0xFFF0E8CC),
              borderRadius: BorderRadius.circular(13),
              child: InkWell(
                borderRadius: BorderRadius.circular(13),
                onTap: () {
                  context.read<ProductsBloc>().add(
                    ProductCategorySelected(category),
                  );
                  context.push('/categories');
                },
                child: Padding(
                  padding: EdgeInsets.all(
                    AppTheme.responsiveExtent(context, 5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (asset != null)
                        ColorFiltered(
                          colorFilter: const ColorFilter.mode(
                            AppTheme.deepOlive,
                            BlendMode.srcIn,
                          ),
                          child: Image.asset(
                            asset,
                            width: AppTheme.responsiveExtent(context, 26),
                            height: AppTheme.responsiveExtent(context, 26),
                            fit: BoxFit.contain,
                          ),
                        )
                      else
                        Icon(
                          _categoryIcon(category),
                          size: AppTheme.responsiveExtent(context, 25),
                          color: AppTheme.deepOlive,
                        ),
                      SizedBox(height: AppTheme.responsiveExtent(context, 3)),
                      Text(
                        _categoryLabel(category),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: AppTheme.responsiveFontSize(context, 8),
                          color: AppTheme.deepOlive,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String? _categoryAsset(String category) {
    final value = category.toLowerCase();
    if (value.contains('electronic') || value.contains('sport')) {
      return AppImages.headphones;
    }
    if (value.contains('jewel')) return AppImages.jewellery;
    if (value.contains('fashion') || value.contains('cloth')) {
      return AppImages.fashion;
    }
    if (value.contains('beauty') || value.contains('home')) {
      return AppImages.shoppingBag;
    }
    return null;
  }

  IconData _categoryIcon(String category) {
    if (category.toLowerCase().contains('sport')) {
      return Icons.fitness_center_rounded;
    }
    return Icons.category_outlined;
  }

  String _categoryLabel(String category) {
    switch (category.toLowerCase()) {
      case 'jewelery':
        return 'Jewellery';
      case "men's clothing":
        return "Men's Wear";
      case "women's clothing":
        return "Women's Wear";
    }
    return category
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}

class _WelcomeOffer extends StatelessWidget {
  const _WelcomeOffer();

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
