import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.orderNumber});
  final String orderNumber;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 44,
                child: Icon(Icons.check, size: 52),
              ),
              const SizedBox(height: 24),
              Text(
                'Order confirmed',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text('Order number: $orderNumber'),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go('/orders'),
                child: const Text('View orders'),
              ),
              TextButton(
                onPressed: () => context.go('/home'),
                child: const Text('Continue shopping'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
