import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../data/models/shop_models.dart';
import '../../blocs/shop/shop_bloc.dart';
import '../../blocs/shop/shop_event.dart';
import '../../blocs/shop/shop_state.dart';
import '../../widgets/store_empty_state.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.address});

  final Address address;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _paymentMethod = 'Cash on Delivery';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Payment'),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,

      titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontSize: AppTheme.responsiveFontSize(context, 18),
      ),
    ),
    body: BlocConsumer<ShopBloc, ShopState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error!)));
        }
        final order = state.lastPlacedOrder;
        if (order != null) {
          context.pushReplacement('/order-success', extra: order);
          context.read<ShopBloc>().add(const OrderSuccessAcknowledged());
        }
      },
      builder: (context, state) {
        if (state is ShopInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.cart.isEmpty) {
          return StoreEmptyState(
            icon: Icons.shopping_bag_outlined,
            title: 'Your bag is empty',
            message: 'Add something to your bag before placing an order.',
            actionLabel: 'Back to cart',
            onAction: () => context.go('/cart'),
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.storeContentMaxWidth,
            ),
            child: ListView(
              padding: EdgeInsets.all(AppTheme.storePagePadding),
              children: [
                Text(
                  'Delivering to',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(widget.address.label),
                    subtitle: Text(
                      '${widget.address.name}\n'
                      '${widget.address.line1}, ${widget.address.city}, '
                      '${widget.address.postalCode}\n${widget.address.phone}',
                    ),
                  ),
                ),
                SizedBox(height: AppTheme.responsiveExtent(context, 16)),
                Text(
                  'Payment method',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Card(
                  child: RadioGroup<String>(
                    groupValue: _paymentMethod,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _paymentMethod = value);
                      }
                    },
                    child: Column(
                      children: [
                        for (final method in const [
                          'Cash on Delivery',
                          'UPI',
                          'Credit/Debit Card',
                        ])
                          RadioListTile<String>(
                            value: method,
                            title: Text(
                              method,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: AppTheme.responsiveExtent(context, 16)),
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: Padding(
                    padding: EdgeInsets.all(
                      AppTheme.responsiveExtent(context, 14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Order total',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          '\$${state.total.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: AppTheme.responsiveExtent(context, 12)),
                FilledButton(
                  onPressed: state.isPlacingOrder
                      ? null
                      : () => context.read<ShopBloc>().add(
                          OrderSubmitted(
                            address: widget.address,
                            paymentMethod: _paymentMethod,
                          ),
                        ),
                  child: state.isPlacingOrder
                      ? const CircularProgressIndicator()
                      : const Text('Place order'),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
