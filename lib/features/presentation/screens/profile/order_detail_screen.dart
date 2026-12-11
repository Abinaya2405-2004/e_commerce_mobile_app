import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../data/models/shop_models.dart';
import '../../blocs/shop/shop_bloc.dart';
import '../../blocs/shop/shop_event.dart';
import '../../blocs/shop/shop_state.dart';
import '../../utils/order_date_label.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final int orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;
    context.read<ShopBloc>().add(const OrdersRequested()  );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Order details'),backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,

        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: AppTheme.responsiveFontSize(context, 18),
        ),),
    body: BlocBuilder<ShopBloc, ShopState>(
      builder: (context, state) {
        if (state is ShopInitial ||
            state.isLoadingOrders && state.orders.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        CustomerOrder? order;
        for (final item in state.orders) {
          if (item.id == widget.orderId) {
            order = item;
            break;
          }
        }
        if (order == null) {
          return Center(child: Text(state.error ?? 'Order not found'));
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.storeContentMaxWidth,
            ),
            child: ListView(
              padding: EdgeInsets.all(AppTheme.storePagePadding),
              children: [
                Card(
                  child: ListTile(
                    title: Text(order.orderNumber),
                    subtitle: Text(
                      '${order.status} · ${orderDateLabel(order.createdAt)}',
                    ),
                    trailing: Text(
                      '\$${order.total.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: AppTheme.responsiveExtent(context, 12)),
                _SectionHeading(title: 'Items'),
                for (final item in order.items)
                  Card(
                    child: ListTile(
                      title: Text(item.title),
                      subtitle: Text('Quantity: ${item.quantity}'),
                      trailing: Text('\$${item.total.toStringAsFixed(2)}'),
                    ),
                  ),
                SizedBox(height: AppTheme.responsiveExtent(context, 12)),
                _SectionHeading(title: 'Delivery address'),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(
                      AppTheme.responsiveExtent(context, 16),
                    ),
                    child: order.address == null
                        ? const Text('Address unavailable')
                        : Text(
                            '${order.address!.name}\n'
                            '${order.address!.line1}\n'
                            '${order.address!.city}, '
                            '${order.address!.postalCode}\n'
                            '${order.address!.phone}',
                          ),
                  ),
                ),
                SizedBox(height: AppTheme.responsiveExtent(context, 12)),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(
                      AppTheme.responsiveExtent(context, 16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Payment: ${order.paymentMethod}'),
                        Text(
                          'Subtotal: \$${order.subtotal.toStringAsFixed(2)}',
                        ),
                        Text(
                          'Discount: -\$${order.discount.toStringAsFixed(2)}',
                        ),
                        Text(
                          'Delivery: \$${order.deliveryFee.toStringAsFixed(2)}',
                        ),
                        const Divider(),
                        Text(
                          'Total: \$${order.total.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: AppTheme.responsiveExtent(context, 8)),
    child: Text(title, style: Theme.of(context).textTheme.titleLarge),
  );
}
