abstract class ProductsEvent {
  const ProductsEvent();
}

class ProductsFetched extends ProductsEvent {
  const ProductsFetched({this.forceRefresh = false});

  final bool forceRefresh;
}

class ProductCategorySelected extends ProductsEvent {
  const ProductCategorySelected(this.category, {this.forceRefresh = false});

  final String? category;
  final bool forceRefresh;
}

class ProductSearchChanged extends ProductsEvent {
  const ProductSearchChanged(this.query);

  final String query;
}
