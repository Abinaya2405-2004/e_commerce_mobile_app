import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/catalog/catalog_cubit.dart';
import '../../widgets/product_card.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});
  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String? selected;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width < 600
        ? 2
        : width < 1000
        ? 3
        : 5;
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (_, state) {
          if (state.isLoading && state.categories.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              SizedBox(
                height: 62,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(8),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: selected == null,
                        onSelected: (_) {
                          setState(() => selected = null);
                          context.read<CatalogCubit>().load();
                        },
                      ),
                    ),
                    for (final category in state.categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: selected == category,
                          onSelected: (_) {
                            setState(() => selected = category);
                            context.read<CatalogCubit>().loadCategory(category);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisExtent: width < 600 ? 270 : 300,
                        ),
                        itemCount: state.products.length,
                        itemBuilder: (_, index) =>
                            ProductCard(product: state.products[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
