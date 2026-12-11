import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/assets/app_images.dart';
import '../../../../core/theme/app_theme.dart';
import '../../blocs/products/products_bloc.dart';
import '../../blocs/products/products_event.dart';

class HomeCategoryRail extends StatelessWidget {
  const HomeCategoryRail({super.key, required this.categories});

  final List<String> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox(height: 8);
    return SizedBox(
      height: AppTheme.responsiveExtent(context, 74),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppTheme.storePagePadding),
        itemCount: categories.length,
        separatorBuilder: (_, _) =>
            SizedBox(width: AppTheme.responsiveExtent(context, 7)),
        itemBuilder: (context, index) {
          final category = categories[index];
          final asset = _categoryAsset(category);
          final colors = Theme.of(context).colorScheme;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return SizedBox(
            width: AppTheme.responsiveExtent(context, 66),
            child: Material(
              color: isDark
                  ? colors.surfaceContainerHigh
                  : const Color(0xFFF0E8CC),
              borderRadius: BorderRadius.circular(13),
              child: InkWell(
                borderRadius: BorderRadius.circular(13),
                onTap: () {
                  context.read<ProductsBloc>().add(
                    ProductCategorySelected(category),
                  );
                  context.push('/categories');
                },
                child: Padding(
                  padding: EdgeInsets.all(
                    AppTheme.responsiveExtent(context, 5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (asset != null)
                        ColorFiltered(
                          colorFilter: ColorFilter.mode(
                            isDark ? colors.primary : AppTheme.deepOlive,
                            BlendMode.srcIn,
                          ),
                          child: Image.asset(
                            asset,
                            width: AppTheme.responsiveExtent(context, 26),
                            height: AppTheme.responsiveExtent(context, 26),
                            fit: BoxFit.contain,
                          ),
                        )
                      else
                        Icon(
                          _categoryIcon(category),
                          size: AppTheme.responsiveExtent(context, 25),
                          color: isDark ? colors.primary : AppTheme.deepOlive,
                        ),
                      SizedBox(height: AppTheme.responsiveExtent(context, 3)),
                      Text(
                        _categoryLabel(category),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: AppTheme.responsiveFontSize(context, 8),
                          color: isDark ? colors.onSurface : AppTheme.deepOlive,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String? _categoryAsset(String category) {
    final value = category.toLowerCase();
    if (value.contains('electronic') || value.contains('sport')) {
      return AppImages.headphones;
    }
    if (value.contains('jewel')) return AppImages.jewellery;
    if (value.contains('fashion') || value.contains('cloth')) {
      return AppImages.fashion;
    }
    if (value.contains('beauty') || value.contains('home')) {
      return AppImages.shoppingBag;
    }
    return null;
  }

  IconData _categoryIcon(String category) {
    if (category.toLowerCase().contains('sport')) {
      return Icons.fitness_center_rounded;
    }
    return Icons.category_outlined;
  }

  String _categoryLabel(String category) {
    switch (category.toLowerCase()) {
      case 'jewelery':
        return 'Jewellery';
      case "men's clothing":
        return "Men's Wear";
      case "women's clothing":
        return "Women's Wear";
    }
    return category
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}
