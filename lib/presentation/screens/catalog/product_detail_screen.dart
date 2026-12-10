// ignore_for_file: unnecessary_underscores
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/catalog/catalog_cubit.dart';
import '../../blocs/shop/shop_cubit.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});
  final int productId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogCubit>().state;
    final matches = catalog.products
        .where((product) => product.id == productId)
        .toList();
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }
    final product = matches.first;
    final wide = MediaQuery.sizeOf(context).width >= 700;
    Widget image = CachedNetworkImage(
      imageUrl: product.image,
      fit: BoxFit.contain,
      placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
      errorWidget: (_, __, ___) =>
          const Center(child: Icon(Icons.broken_image)),
    );
    Widget info = SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.category.toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Text(product.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 20),
              const SizedBox(width: 4),
              Text(product.rating.toStringAsFixed(1)),
              if (product.ratingCount > 0) ...[
                const SizedBox(width: 8),
                Text(
                  '${product.ratingCount} reviews',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Text(product.description),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => context.read<ShopCubit>().addToCart(product),
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: const Text('Add to cart'),
                ),
              ),
              const SizedBox(width: 12),
              BlocBuilder<ShopCubit, ShopState>(
                builder: (_, state) => IconButton.filledTonal(
                  onPressed: () =>
                      context.read<ShopCubit>().toggleWishlist(product),
                  icon: Icon(
                    state.wishlistIds.contains(product.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: wide
          ? Row(
              children: [
                Expanded(flex: 5, child: image),
                Expanded(flex: 5, child: info),
              ],
            )
          : Column(
              children: [
                SizedBox(height: 300, child: image),
                Expanded(child: info),
              ],
            ),
    );
  }
}
