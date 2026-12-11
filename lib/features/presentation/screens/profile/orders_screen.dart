// ignore_for_file: unnecessary_underscores
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../blocs/shop/shop_bloc.dart';
import '../../blocs/shop/shop_event.dart';
import '../../blocs/shop/shop_state.dart';
import '../../widgets/store_empty_state.dart';
import '../../utils/order_date_label.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;
    context.read<ShopBloc>().add(const OrdersRequested());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My orders'), backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,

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
        if (state is ShopInitial ||
            state.isLoadingOrders && state.orders.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.orders.isEmpty) {
          if (state.error != null) {
            return StoreEmptyState(
              icon: Icons.error_outline,
              title: 'Orders unavailable',
              message: state.error!,
              actionLabel: 'Try again',
              onAction: () =>
                  context.read<ShopBloc>().add(const OrdersRequested()),
            );
          }
          return StoreEmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No orders yet',
            message: 'Your order history will appear here after checkout.',
            actionLabel: 'Start shopping',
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
              itemCount: state.orders.length,
              separatorBuilder: (_, _) =>
                  SizedBox(height: AppTheme.responsiveExtent(context, 8)),
              itemBuilder: (context, index) {
                final order = state.orders[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push('/orders/${order.id}'),
                    child: Padding(
                      padding: EdgeInsets.all(
                        AppTheme.responsiveExtent(context, 14),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.secondaryContainer,
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            child: const Icon(Icons.receipt_long_outlined),
                          ),
                          SizedBox(
                            width: AppTheme.responsiveExtent(context, 12),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order.orderNumber,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                SizedBox(
                                  height: AppTheme.responsiveExtent(context, 4),
                                ),
                                Text(
                                  '${order.status} · ${orderDateLabel(order.createdAt)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: AppTheme.responsiveExtent(context, 8),
                          ),
                          Text(
                            '\$${order.total.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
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
