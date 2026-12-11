import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../blocs/products/products_bloc.dart';
import '../../blocs/products/products_event.dart';
import '../../blocs/products/products_state.dart';
import '../../widgets/product_grid.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,

        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: AppTheme.responsiveFontSize(context, 18),
        ),
      ),
      body: BlocBuilder<ProductsBloc, ProductsState>(
        builder: (context, state) {
          if ((state is ProductsInitial || state is ProductsLoading) &&
              state.categories.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.storeContentMaxWidth,
              ),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppTheme.storePagePadding,
                        AppTheme.responsiveExtent(context, 12),
                        AppTheme.storePagePadding,
                        AppTheme.responsiveExtent(context, 16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Explore our collection',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: AppTheme.responsiveFontSize(
                                context,
                                AppTheme.productTitleFontSize,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: AppTheme.responsiveExtent(context, 5),
                          ),
                          Text(
                            'Browse a little, find a lot to love.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: AppTheme.responsiveExtent(context, 48),
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(
                          horizontal: AppTheme.storePagePadding,
                        ),
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                              right: AppTheme.responsiveExtent(context, 8),
                            ),
                            child: _CategoryChip(
                              label: 'All',
                              selected: state.activeCategory == null,
                              onSelected: () {
                                context.read<ProductsBloc>().add(
                                  const ProductCategorySelected(null),
                                );
                              },
                            ),
                          ),
                          for (final category in state.categories)
                            Padding(
                              padding: EdgeInsets.only(
                                right: AppTheme.responsiveExtent(context, 8),
                              ),
                              child: _CategoryChip(
                                label: category,
                                selected: state.activeCategory == category,
                                onSelected: () {
                                  context.read<ProductsBloc>().add(
                                    ProductCategorySelected(category),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppTheme.storePagePadding,
                        AppTheme.storeSectionGap,
                        AppTheme.storePagePadding,
                        AppTheme.responsiveExtent(context, 10),
                      ),
                      child: Text(
                        state.activeCategory ?? 'Popular right now',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: AppTheme.responsiveFontSize(
                            context,
                            AppTheme.productTitleFontSize,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (state is ProductsInitial ||
                      state is ProductsLoading && state.products.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (state is ProductsFailure)
                    SliverFillRemaining(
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
                    )
                  else if (state.products.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text('No products found')),
                    )
                  else
                    ProductGridSliver(
                      products: state.products,
                      padding: EdgeInsets.symmetric(
                        horizontal: AppTheme.storePagePadding,
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: AppTheme.responsiveExtent(context, 24),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onSelected(),
    showCheckmark: false,
    avatar: Icon(
      selected ? Icons.check_rounded : Icons.category_outlined,
      size: AppTheme.responsiveExtent(context, 16),
    ),
  );
}
