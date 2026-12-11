import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../blocs/products/products_bloc.dart';
import '../../blocs/products/products_event.dart';
import '../../blocs/products/products_state.dart';
import '../../widgets/product_grid.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _focusNode = FocusNode();

    // Dispatch initial query if any, otherwise clear previous search state.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductsBloc>().add(
        ProductSearchChanged(widget.initialQuery),
      );
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    context.read<ProductsBloc>().add(ProductSearchChanged(value));
  }

  void _clearQuery() {
    _controller.clear();
    context.read<ProductsBloc>().add(const ProductSearchChanged(''));
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: theme.brightness == Brightness.dark
            ? colors.surface
            : AppTheme.deepOlive,
        foregroundColor: theme.brightness == Brightness.dark
            ? colors.onSurface
            : AppTheme.paper,
        elevation: 0,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: _SearchBar(
            controller: _controller,
            focusNode: _focusNode,
            onChanged: _onQueryChanged,
            onClear: _clearQuery,
          ),
        ),
        // Back arrow uses the foreground color automatically.
      ),
      body: const _SearchBody(),
    );
  }
}

// ── Search input bar inside the AppBar ──────────────────────────────────────

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final fieldColor = isDark
        ? colors.surfaceContainerHighest
        : const Color(0xFFF7F1DE);
    final fieldTextColor = isDark ? colors.onSurface : AppTheme.deepOlive;

    return SizedBox(
      height: 42,
      child: Material(
        color: fieldColor,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => TextField(
            controller: controller,
            focusNode: focusNode,
            textInputAction: TextInputAction.search,
            textAlignVertical: TextAlignVertical.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: fieldTextColor,
              fontSize: AppTheme.responsiveFontSize(context, 14),
            ),
            decoration: InputDecoration(
              hintText: 'Search for products...',
              hintStyle: TextStyle(
                color: fieldTextColor.withValues(alpha: 0.6),
                fontSize: AppTheme.responsiveFontSize(context, 14),
              ),
              prefixIcon: Icon(Icons.search_rounded, color: fieldTextColor),
              suffixIcon: value.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: onClear,
                      icon: Icon(Icons.close_rounded, color: fieldTextColor),
                    )
                  : null,
              isDense: true,
              filled: false,
              contentPadding: EdgeInsets.zero,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}

// ── Search results body ──────────────────────────────────────────────────────

class _SearchBody extends StatelessWidget {
  const _SearchBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsBloc, ProductsState>(
      buildWhen: (prev, curr) =>
          prev.products != curr.products ||
          prev.searchQuery != curr.searchQuery ||
          (prev is ProductsLoading) != (curr is ProductsLoading),
      builder: (context, state) {
        // Loading — no cached products yet.
        if (state is ProductsLoading && state.products.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        // Empty query — show hint.
        if (state.searchQuery.isEmpty) {
          return _EmptyHint(
            icon: Icons.search_rounded,
            message: 'Start typing to find products',
          );
        }

        // No results for the current query.
        if (state.products.isEmpty) {
          return _EmptyHint(
            icon: Icons.sentiment_dissatisfied_outlined,
            message: 'No results for "${state.searchQuery}"',
            sub: 'Try a different keyword',
          );
        }

        // Results.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppTheme.storePagePadding,
                12,
                AppTheme.storePagePadding,
                4,
              ),
              child: Text(
                '${state.products.length} result${state.products.length == 1 ? '' : 's'} for "${state.searchQuery}"',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  ProductGridSliver(
                    products: state.products,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppTheme.storePagePadding,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.icon, required this.message, this.sub});

  final IconData icon;
  final String message;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: colors.outlineVariant),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (sub != null) ...[
              const SizedBox(height: 6),
              Text(
                sub!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.outlineVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
