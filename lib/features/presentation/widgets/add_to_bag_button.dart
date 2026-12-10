import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../data/models/product.dart';
import '../blocs/shop/shop_bloc.dart';
import '../blocs/shop/shop_event.dart';
import '../blocs/shop/shop_state.dart';

Future<ShopState> addProductToBag(BuildContext context, Product product) {
  final bloc = context.read<ShopBloc>();
  final previousCount = bloc.state.cartCount;
  final completed = bloc.stream.firstWhere(
    (state) => state.error != null || state.cartCount > previousCount,
  );
  bloc.add(CartItemAdded(product));
  return completed;
}

class AddToBagButton extends StatefulWidget {
  const AddToBagButton({
    super.key,
    required this.product,
    this.compact = false,
  });

  final Product product;
  final bool compact;

  @override
  State<AddToBagButton> createState() => _AddToBagButtonState();
}

class _AddToBagButtonState extends State<AddToBagButton> {
  bool _isAdding = false;

  Future<void> _addToBag() async {
    if (_isAdding) return;
    setState(() => _isAdding = true);
    try {
      final result = await addProductToBag(context, widget.product);
      if (!mounted) return;
      final message = result.error ?? 'Added to your bag';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.compact) {
      return IconButton.filledTonal(
        tooltip: 'Add to bag',
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints.tightFor(width: 34, height: 34),
        padding: EdgeInsets.zero,
        iconSize: 18,
        onPressed: _isAdding ? null : _addToBag,
        icon: _isAdding
            ? SizedBox(
                width: AppTheme.responsiveExtent(context, 16),
                height: AppTheme.responsiveExtent(context, 16),
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add_shopping_cart_rounded),
      );
    }
    return FilledButton.icon(
      onPressed: _isAdding ? null : _addToBag,
      icon: _isAdding
          ? SizedBox(
              width: AppTheme.responsiveExtent(context, 17),
              height: AppTheme.responsiveExtent(context, 17),
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.shopping_bag_outlined),
      label: const Text('Add to bag', maxLines: 1),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        padding: EdgeInsets.symmetric(
          horizontal: AppTheme.responsiveExtent(context, 8),
        ),
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: AppTheme.responsiveFontSize(context, 13),
        ),
      ),
    );
  }
}
