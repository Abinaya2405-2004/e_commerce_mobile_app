// ignore_for_file: unnecessary_underscores
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/shop_repository.dart';
import '../../blocs/shop/shop_cubit.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: shop.wishlistIds.isEmpty
          ? const Center(child: Text('Your wishlist is empty'))
          : FutureBuilder(
              future: context.read<ShopRepository>().wishlistProducts(),
              builder: (_, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final products = snapshot.data!;
                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final product = products[index];
                    return Card(
                      child: ListTile(
                        onTap: () => context.push('/product/${product.id}'),
                        leading: SizedBox(
                          width: 64,
                          child: CachedNetworkImage(
                            imageUrl: product.image,
                            fit: BoxFit.contain,
                          ),
                        ),
                        title: Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.favorite),
                          onPressed: () =>
                              context.read<ShopCubit>().toggleWishlist(product),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
