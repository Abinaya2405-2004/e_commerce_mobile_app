import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../blocs/products/products_bloc.dart';
import '../../blocs/products/products_event.dart';
import '../../blocs/products/products_state.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_grid.dart';
import '../../widgets/flash_widget/flash_sale_banner.dart';
import '../../widgets/promo_carousel.dart';
import 'home_category_rail.dart';
import 'home_header.dart';
import 'home_section_widgets.dart';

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
  @override
  void initState() {
    super.initState();
    // When this screen is (re)entered — from initial load or popping back from
    // the search screen — reset any active search query so the full product
    // grid is shown rather than a stale filtered result.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<ProductsBloc>();
      if (bloc.state.searchQuery.isNotEmpty) {
        bloc.add(const ProductSearchChanged(''));
      }
    });
  }

  @override
  void dispose() {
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
    value: SystemUiOverlayStyle(
      statusBarColor: Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.surface
          : AppTheme.deepOlive,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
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
                SliverToBoxAdapter(child: const HomeStoreHeader()),
                // SizedBox(height: AppTheme.responsiveExtent(context, 11)),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: AppTheme.responsiveExtent(context, 11),
                  ),
                ),

                SliverToBoxAdapter(child: const FlashSaleBanner()),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: AppTheme.responsiveExtent(context, 12),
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
                  child: SizedBox(
                    height: AppTheme.responsiveExtent(context, 12),
                  ),
                ),
                SliverToBoxAdapter(
                  child: HomeSectionHeading(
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
                    builder: (context, state) => HomeCategoryRail(
                      categories: state.categories.isEmpty
                          ? _fallbackCategories
                          : state.categories,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: HomeSectionHeading(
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
                    child: const HomeWelcomeOffer(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: HomeSectionHeading(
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
                  buildWhen: (prev, curr) =>
                      prev.products != curr.products ||
                      (prev is ProductsInitial || prev is ProductsLoading) !=
                          (curr is ProductsInitial ||
                              curr is ProductsLoading) ||
                      (prev is ProductsFailure) != (curr is ProductsFailure),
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
