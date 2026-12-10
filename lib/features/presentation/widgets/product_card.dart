// ignore_for_file: unnecessary_underscores
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../data/models/product.dart';
import '../blocs/shop/shop_bloc.dart';
import '../blocs/shop/shop_event.dart';
import '../blocs/shop/shop_state.dart';
import 'add_to_bag_button.dart';
import 'store_network_image.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.width});

  final Product product;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final imagePadding = AppTheme.responsiveExtent(context, 12);
    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.all(AppTheme.responsiveExtent(context, 5)),
        child: InkWell(
          onTap: () => context.push('/product/${product.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(imagePadding),
                      child: StoreNetworkImage(
                        url: product.image,
                        fit: BoxFit.contain,
                        placeholder: Center(
                          child: Icon(
                            Icons.shopping_bag_outlined,
                            color: colorScheme.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        errorPlaceholder: Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: colorScheme.outline,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: imagePadding * 0.5,
                      top: imagePadding * 0.5,
                      child: BlocBuilder<ShopBloc, ShopState>(
                        buildWhen: (prev, curr) =>
                            prev.wishlistIds.contains(product.id) !=
                            curr.wishlistIds.contains(product.id),
                        builder: (context, state) {
                          final isSaved = state.wishlistIds.contains(
                            product.id,
                          );
                          return Material(
                            color: colorScheme.surface.withValues(alpha: 0.94),
                            shape: const CircleBorder(),
                            child: IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: isSaved
                                  ? 'Remove from wishlist'
                                  : 'Add to wishlist',
                              icon: Icon(
                                isSaved
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: isSaved
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                              ),
                              onPressed: () => context.read<ShopBloc>().add(
                                WishlistToggled(product),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      right: imagePadding * 0.5,
                      bottom: imagePadding * 0.5,
                      child: AddToBagButton(product: product, compact: true),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  imagePadding,
                  0,
                  imagePadding,
                  imagePadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: imagePadding * 0.35),
                    Row(
                      children: [
                        if (product.rating > 0) ...[
                          Icon(
                            Icons.star_rounded,
                            size: AppTheme.responsiveExtent(context, 15),
                            color: AppTheme.accent,
                          ),
                          SizedBox(width: imagePadding * 0.2),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                        ] else
                          const Spacer(),
                        Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
