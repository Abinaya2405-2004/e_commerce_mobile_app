// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../data/models/shop_models.dart';
import '../../blocs/shop/shop_bloc.dart';
import '../../blocs/shop/shop_event.dart';
import '../../blocs/shop/shop_state.dart';
import '../../widgets/store_empty_state.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _requestedAddresses = false;
  int? _selectedAddressId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requestedAddresses) return;
    _requestedAddresses = true;
    context.read<ShopBloc>().add(const AddressesRequested());
  }

  Future<void> _addAddress() async {
    final input = await context.push<AddressInput>('/addresses/add');
    if (input == null || !mounted) return;
    context.read<ShopBloc>().add(AddressAdded(input));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Checkout'),backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,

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
            state.isLoadingAddresses && state.addresses.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.cart.isEmpty) {
          return StoreEmptyState(
            icon: Icons.shopping_bag_outlined,
            title: 'Your bag is empty',
            message: 'Add something to your bag before checking out.',
            actionLabel: 'Back to cart',
            onAction: () => context.go('/cart'),
          );
        }
        final addresses = state.addresses;
        final selected = _selectedAddressId == null
            ? (addresses.isEmpty ? null : addresses.first)
            : _addressWithId(addresses, _selectedAddressId!) ??
                  (addresses.isEmpty ? null : addresses.first);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.storeContentMaxWidth,
            ),
            child: ListView(
              padding: EdgeInsets.all(AppTheme.storePagePadding),
              children: [
                _SectionTitle(title: 'Delivery address'),
                if (addresses.isEmpty)
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppTheme.storePagePadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'No delivery address saved yet. Add one to continue.',
                          ),
                          SizedBox(
                            height: AppTheme.responsiveExtent(context, 12),
                          ),
                          OutlinedButton.icon(
                            onPressed: _addAddress,
                            icon: const Icon(Icons.add_location_alt_outlined),
                            label: const Text('Add address'),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _addAddress,
                      icon: const Icon(Icons.add_location_alt_outlined),
                      label: const Text('Add address'),
                    ),
                  ),
                  RadioGroup<int>(
                    groupValue: selected?.id,
                    onChanged: (value) =>
                        setState(() => _selectedAddressId = value),
                    child: Column(
                      children: [
                        for (final address in addresses)
                          Card(
                            child: RadioListTile<int>(
                              value: address.id,
                              title: Text(address.label),
                              subtitle: Text(
                                '${address.name}\n${address.line1}, '
                                '${address.cityStatePostalCode}\n'
                                '${address.phone}',
                              ),
                              secondary: const Icon(Icons.location_on_outlined),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: AppTheme.responsiveExtent(context, 16)),
                _SectionTitle(title: 'Order summary'),
                _OrderSummary(state: state),
                SizedBox(height: AppTheme.responsiveExtent(context, 16)),
                FilledButton(
                  onPressed: selected == null
                      ? null
                      : () => context.push('/payment', extra: selected),
                  child: const Text('Continue to payment'),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  Address? _addressWithId(List<Address> addresses, int id) {
    for (final address in addresses) {
      if (address.id == id) return address;
    }
    return null;
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: AppTheme.responsiveExtent(context, 10)),
    child: Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.state});
  final ShopState state;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: Padding(
      padding: EdgeInsets.all(AppTheme.responsiveExtent(context, 14)),
      child: Column(
        children: [
          for (var index = 0; index < state.cart.length; index++) ...[
            _CheckoutItemRow(item: state.cart[index]),
            if (index + 1 < state.cart.length) const Divider(),
          ],
          const Divider(),
          _PriceRow(label: 'Subtotal', amount: state.subtotal),
          _PriceRow(label: 'Discount', amount: -state.discount),
          _PriceRow(label: 'Delivery fee', amount: state.deliveryFee),
          const Divider(),
          _PriceRow(label: 'Total', amount: state.total, isTotal: true),
        ],
      ),
    ),
  );
}

class _CheckoutItemRow extends StatelessWidget {
  const _CheckoutItemRow({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      vertical: AppTheme.responsiveExtent(context, 4),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Each: \$${item.price.toStringAsFixed(2)}  '
                    'Qty: ${item.quantity}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            SizedBox(width: AppTheme.responsiveExtent(context, 12)),
            Text('\$${item.total.toStringAsFixed(2)}'),
          ],
        ),
      ],
    ),
  );
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.amount,
    this.isTotal = false,
  });

  final String label;
  final double amount;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final style = isTotal
        ? Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: AppTheme.responsiveExtent(context, 4),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text('\$${amount.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}
