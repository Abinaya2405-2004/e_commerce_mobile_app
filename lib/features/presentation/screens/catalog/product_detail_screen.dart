// ignore_for_file: unnecessary_underscores
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../data/models/product.dart';
import '../../blocs/products/products_bloc.dart';
import '../../blocs/shop/shop_bloc.dart';
import '../../blocs/shop/shop_event.dart';
import '../../blocs/shop/shop_state.dart';
import '../../widgets/add_to_bag_button.dart';
import '../../widgets/store_network_image.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});
  final int productId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<ProductsBloc>().state;
    final products = catalog.products
        .where((product) => product.id == productId)
        .toList();
    if (products.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }

    final product = products.first;
    final wide =
        MediaQuery.sizeOf(context).width >= AppTheme.storeWideBreakpoint;
    final image = Container(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      padding: EdgeInsets.all(AppTheme.responsiveExtent(context, 28)),
      child: StoreNetworkImage(
        url: product.image,
        fit: BoxFit.contain,
        placeholder: const Center(child: CircularProgressIndicator()),
        errorPlaceholder: const Center(
          child: Icon(Icons.image_not_supported_outlined),
        ),
      ),
    );
    final details = _ProductInformation(product: product);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details'),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,

        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: AppTheme.responsiveFontSize(context, 18),
        ),
      ),
      body: wide
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.storeContentMaxWidth,
                ),
                child: Row(
                  children: [
                    Expanded(flex: 5, child: image),
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.all(AppTheme.storePagePadding),
                        child: details,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: AspectRatio(
                    aspectRatio: AppTheme.productDetailImageAspectRatio,
                    child: image,
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.all(AppTheme.storePagePadding),
                  sliver: SliverToBoxAdapter(child: details),
                ),
              ],
            ),
    );
  }
}

class _ProductInformation extends StatefulWidget {
  const _ProductInformation({required this.product});

  final Product product;

  @override
  State<_ProductInformation> createState() => _ProductInformationState();
}

class _ProductInformationState extends State<_ProductInformation> {
  bool _isBuying = false;

  Future<void> _buyNow() async {
    if (_isBuying) return;
    setState(() => _isBuying = true);
    try {
      final result = await addProductToBag(context, widget.product);
      if (!mounted) return;
      if (result.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(result.error!)));
      } else {
        context.push('/checkout');
      }
    } finally {
      if (mounted) setState(() => _isBuying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppTheme.responsiveExtent(context, 10),
            vertical: AppTheme.responsiveExtent(context, 6),
          ),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          ),
          child: Text(
            product.category.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
        ),
        SizedBox(height: AppTheme.responsiveExtent(context, 12)),
        Text(
          product.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: AppTheme.responsiveFontSize(
              context,
              AppTheme.productTitleFontSize,
            ),
          ),
        ),
        SizedBox(height: AppTheme.responsiveExtent(context, 10)),
        Row(
          children: [
            Icon(
              Icons.star_rounded,
              color: AppTheme.accent,
              size: AppTheme.responsiveExtent(context, 19),
            ),
            SizedBox(width: AppTheme.responsiveExtent(context, 4)),
            Text(product.rating.toStringAsFixed(1)),
            if (product.ratingCount > 0) ...[
              SizedBox(width: AppTheme.responsiveExtent(context, 8)),
              Text(
                '${product.ratingCount} reviews',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: AppTheme.responsiveExtent(context, 12)),
        Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: AppTheme.responsiveFontSize(
              context,
              AppTheme.productPriceFontSize,
            ),
            color: scheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: AppTheme.responsiveExtent(context, 16)),
        Text('About this item', style: theme.textTheme.titleMedium),
        SizedBox(height: AppTheme.responsiveExtent(context, 6)),
        Text(
          product.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.55,
            color: scheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: AppTheme.responsiveExtent(context, 22)),
        Row(
          children: [
            Expanded(child: AddToBagButton(product: product)),
            SizedBox(width: AppTheme.responsiveExtent(context, 7)),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isBuying ? null : _buyNow,
                icon: _isBuying
                    ? SizedBox(
                        width: AppTheme.responsiveExtent(context, 16),
                        height: AppTheme.responsiveExtent(context, 16),
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.bolt_rounded),
                label: const Text('Buy now', maxLines: 1),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  padding: EdgeInsets.symmetric(
                    horizontal: AppTheme.responsiveExtent(context, 7),
                  ),
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontSize: AppTheme.responsiveFontSize(context, 13),
                  ),
                ),
              ),
            ),
            SizedBox(width: AppTheme.responsiveExtent(context, 5)),
            BlocBuilder<ShopBloc, ShopState>(
              builder: (context, state) {
                final isSaved = state.wishlistIds.contains(product.id);
                return IconButton.filledTonal(
                  tooltip: isSaved ? 'Remove from wishlist' : 'Add to wishlist',
                  onPressed: () =>
                      context.read<ShopBloc>().add(WishlistToggled(product)),
                  icon: Icon(
                    isSaved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
