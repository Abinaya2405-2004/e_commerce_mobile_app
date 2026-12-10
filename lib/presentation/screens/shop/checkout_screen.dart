// ignore_for_file: use_build_context_synchronously, deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models/shop_models.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../blocs/shop/shop_cubit.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Future<List<Address>>? addresses;
  Address? selected;
  String paymentMethod = 'Cash on Delivery';
  bool placing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    addresses ??= context.read<ShopRepository>().addresses();
  }

  Future<void> addAddress() async {
    final input = await showDialog<AddressInput>(
      context: context,
      builder: (_) => const _AddressDialog(),
    );
    if (input == null) return;
    await context.read<ShopRepository>().addAddress(input);
    setState(() {
      addresses = context.read<ShopRepository>().addresses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: state.cart.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : FutureBuilder<List<Address>>(
              future: addresses,
              builder: (_, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = snapshot.data!;
                if (selected == null && list.isNotEmpty) selected = list.first;
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Delivery address',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: addAddress,
                      icon: const Icon(Icons.add),
                      label: const Text('Add address'),
                    ),
                    const SizedBox(height: 8),
                    if (list.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Add a delivery address to continue'),
                        ),
                      ),
                    for (final address in list)
                      Card(
                        child: RadioListTile<Address>(
                          value: address,
                          groupValue: selected,
                          onChanged: (value) =>
                              setState(() => selected = value),
                          title: Text(address.label),
                          subtitle: Text(
                            '${address.name}\n${address.line1}, ${address.city}, ${address.postalCode}\n${address.phone}',
                            style: const TextStyle(height: 1.4),
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Text(
                      'Payment method',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: [
                          for (final method in const [
                            'Cash on Delivery',
                            'UPI',
                            'Credit/Debit Card',
                          ])
                            RadioListTile<String>(
                              value: method,
                              groupValue: paymentMethod,
                              onChanged: (value) =>
                                  setState(() => paymentMethod = value!),
                              title: Text(method),
                              subtitle: method == 'Cash on Delivery'
                                  ? const Text('No payment details required')
                                  : const Text(
                                      'Demo selection - no payment will be processed',
                                    ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Subtotal'),
                      trailing: Text('\$${state.subtotal.toStringAsFixed(2)}'),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Demo discount (10%)'),
                      trailing: Text('-\$${state.discount.toStringAsFixed(2)}'),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Delivery fee'),
                      trailing: Text(
                        '\$${state.deliveryFee.toStringAsFixed(2)}',
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Total',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: Text(
                        '\$${state.total.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: selected == null || placing
                          ? null
                          : () async {
                              setState(() => placing = true);
                              try {
                                final order = await context
                                    .read<ShopRepository>()
                                    .placeOrder(selected!, paymentMethod);
                                if (!mounted) return;
                                context.read<ShopCubit>().refresh();
                                context.go(
                                  '/order-success',
                                  extra: order.orderNumber,
                                );
                              } catch (error) {
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Order could not be saved: $error',
                                    ),
                                  ),
                                );
                              } finally {
                                if (mounted) setState(() => placing = false);
                              }
                            },
                      child: placing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Place order'),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _AddressDialog extends StatefulWidget {
  const _AddressDialog();
  @override
  State<_AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<_AddressDialog> {
  final form = GlobalKey<FormState>();
  final controllers = List.generate(6, (_) => TextEditingController());

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = [
      'Label',
      'Full name',
      'Phone',
      'Address',
      'City',
      'Postal code',
    ];
    return AlertDialog(
      title: const Text('Add address'),
      content: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < controllers.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    controller: controllers[i],
                    decoration: InputDecoration(labelText: labels[i]),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Required'
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!form.currentState!.validate()) return;
            Navigator.pop(
              context,
              AddressInput(
                label: controllers[0].text,
                name: controllers[1].text,
                phone: controllers[2].text,
                line1: controllers[3].text,
                city: controllers[4].text,
                postalCode: controllers[5].text,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
