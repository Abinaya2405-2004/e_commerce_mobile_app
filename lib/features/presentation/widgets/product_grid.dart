import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../data/models/product.dart';
import 'product_card.dart';

class ProductGridSliver extends StatelessWidget {
  const ProductGridSliver({
    super.key,
    required this.products,
    this.padding = EdgeInsets.zero,
  });

  final List<Product> products;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: padding,
    sliver: SliverGrid(
      delegate: SliverChildBuilderDelegate(
        (context, index) => ProductCard(product: products[index]),
        childCount: products.length,
      ),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: AppTheme.productGridMaxWidth,
        childAspectRatio: AppTheme.productCardAspectRatio,
        mainAxisSpacing: AppTheme.storeGridGap,
        crossAxisSpacing: AppTheme.storeGridGap,
      ),
    ),
  );
}
