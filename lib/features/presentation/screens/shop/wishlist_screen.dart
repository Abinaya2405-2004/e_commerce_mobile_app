// ignore_for_file: unnecessary_underscores
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../blocs/shop/shop_bloc.dart';
import '../../blocs/shop/shop_event.dart';
import '../../blocs/shop/shop_state.dart';
import '../../widgets/store_network_image.dart';
import '../../widgets/store_empty_state.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saved favorites'), backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,

        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: AppTheme.responsiveFontSize(context, 18),
        ),),
    body: BlocConsumer<ShopBloc, ShopState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      builder: (context, state) {
        if (state is ShopInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.wishlistProducts.isEmpty) {
          return StoreEmptyState(
            icon: Icons.favorite_border_rounded,
            title: 'Your wishlist is empty',
            message: 'Save the pieces you love and find them here later.',
            actionLabel: 'Explore products',
            onAction: () => context.go('/home'),
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.storeContentMaxWidth,
            ),
            child: ListView.separated(
              padding: EdgeInsets.all(AppTheme.storePagePadding),
              itemCount: state.wishlistProducts.length,
              separatorBuilder: (_, _) =>
                  SizedBox(height: AppTheme.responsiveExtent(context, 8)),
              itemBuilder: (context, index) {
                final product = state.wishlistProducts[index];
                final imageSize = AppTheme.responsiveExtent(context, 82);
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push('/product/${product.id}'),
                    child: Padding(
                      padding: EdgeInsets.all(
                        AppTheme.responsiveExtent(context, 10),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: imageSize,
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Container(
                                padding: EdgeInsets.all(imageSize * 0.1),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.controlRadius,
                                  ),
                                ),
                                child: StoreNetworkImage(
                                  url: product.image,
                                  fit: BoxFit.contain,
                                  errorPlaceholder: const Icon(
                                    Icons.image_not_supported_outlined,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: AppTheme.responsiveExtent(context, 12),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                SizedBox(
                                  height: AppTheme.responsiveExtent(context, 6),
                                ),
                                Text(
                                  '\$${product.price.toStringAsFixed(2)}',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove from wishlist',
                            onPressed: () => context.read<ShopBloc>().add(
                              WishlistToggled(product),
                            ),
                            icon: const Icon(Icons.favorite_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    ),
  );
}
