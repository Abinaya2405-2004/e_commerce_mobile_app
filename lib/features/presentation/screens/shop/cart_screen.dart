import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../data/models/shop_models.dart';
import '../../blocs/shop/shop_bloc.dart';
import '../../blocs/shop/shop_event.dart';
import '../../blocs/shop/shop_state.dart';
import '../../widgets/store_empty_state.dart';
import '../../widgets/store_network_image.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your bag'), backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,

        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: AppTheme.responsiveFontSize(context, 18),
        ),),
    body: BlocBuilder<ShopBloc, ShopState>(
      builder: (context, state) {
        if (state.cart.isEmpty) {
          return StoreEmptyState(
            icon: Icons.shopping_bag_outlined,
            title: 'Your bag is waiting',
            message: 'Explore the collection and add something you love.',
            actionLabel: 'Continue shopping',
            onAction: () => context.go('/home'),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.all(AppTheme.storePagePadding),
                itemCount: state.cart.length,
                separatorBuilder: (_, _) =>
                    SizedBox(height: AppTheme.responsiveExtent(context, 8)),
                itemBuilder: (context, index) {
                  final item = state.cart[index];
                  final imageSize = AppTheme.responsiveExtent(context, 80);
                  return Card(
                    child: Padding(
                      padding: EdgeInsets.all(
                        AppTheme.responsiveExtent(context, 10),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: imageSize,
                            height: imageSize,
                            child: StoreNetworkImage(
                              url: item.image,
                              fit: BoxFit.contain,
                              errorPlaceholder: const Icon(
                                Icons.image_not_supported_outlined,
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
                                  item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                SizedBox(
                                  height: AppTheme.responsiveExtent(context, 4),
                                ),
                                Text(
                                  'Each: \$${item.price.toStringAsFixed(2)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Text(
                                  'Total: \$${item.total.toStringAsFixed(2)}',
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                _QuantityControl(item: item),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            _CartSummary(
              subtotal: state.subtotal,
              onCheckout: () => context.push('/checkout'),
            ),
          ],
        );
      },
    ),
  );
}

class _QuantityControl extends StatelessWidget {
  const _QuantityControl({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'Decrease quantity',
        onPressed: () => context.read<ShopBloc>().add(
          CartQuantityChanged(
            productId: item.productId,
            quantity: item.quantity - 1,
          ),
        ),
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.remove),
      ),
      SizedBox(
        width: AppTheme.responsiveExtent(context, 26),
        child: Text('${item.quantity}', textAlign: TextAlign.center),
      ),
      IconButton(
        tooltip: 'Increase quantity',
        onPressed: () => context.read<ShopBloc>().add(
          CartQuantityChanged(
            productId: item.productId,
            quantity: item.quantity + 1,
          ),
        ),
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.add),
      ),
    ],
  );
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({required this.subtotal, required this.onCheckout});

  final double subtotal;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Card(
        margin: EdgeInsets.fromLTRB(
          AppTheme.storePagePadding,
          AppTheme.responsiveExtent(context, 8),
          AppTheme.storePagePadding,
          AppTheme.responsiveExtent(context, 12),
        ),
        color: theme.colorScheme.secondaryContainer,
        child: Padding(
          padding: EdgeInsets.all(AppTheme.responsiveExtent(context, 14)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Subtotal', style: theme.textTheme.bodySmall),
                    Text(
                      '\$${subtotal.toStringAsFixed(2)}',
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: onCheckout,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 54),
                ),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Checkout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
