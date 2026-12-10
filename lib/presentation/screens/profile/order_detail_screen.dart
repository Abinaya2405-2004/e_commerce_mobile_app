import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/shop_models.dart';
import '../../../data/repositories/shop_repository.dart';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final int orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: FutureBuilder<List<CustomerOrder>>(
        future: context.read<ShopRepository>().orders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Could not load order: ${snapshot.error}'),
            );
          }
          final matches = snapshot.data
              ?.where((order) => order.id == orderId)
              .toList();
          if (matches == null || matches.isEmpty) {
            return const Center(child: Text('Order not found'));
          }
          final order = matches.first;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  title: Text(order.orderNumber),
                  subtitle: Text(
                    '${order.status} • ${order.createdAt.substring(0, 10)}',
                  ),
                  trailing: Text(
                    '\$${order.total.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('Items', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final item in order.items)
                Card(
                  child: ListTile(
                    title: Text(item.title),
                    subtitle: Text('Quantity: ${item.quantity}'),
                    trailing: Text('\$${item.total.toStringAsFixed(2)}'),
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                'Delivery address',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: order.address == null
                      ? const Text('Address unavailable')
                      : Text(
                          '${order.address!.name}\n${order.address!.line1}\n'
                          '${order.address!.city}, ${order.address!.postalCode}\n'
                          '${order.address!.phone}',
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Payment: ${order.paymentMethod}'),
                      Text('Subtotal: \$${order.subtotal.toStringAsFixed(2)}'),
                      Text('Discount: -\$${order.discount.toStringAsFixed(2)}'),
                      Text(
                        'Delivery: \$${order.deliveryFee.toStringAsFixed(2)}',
                      ),
                      const Divider(),
                      Text(
                        'Total: \$${order.total.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
