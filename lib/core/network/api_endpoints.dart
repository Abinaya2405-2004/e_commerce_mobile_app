abstract final class ApiEndpoints {
  static const baseUrl = 'https://fakestoreapi.com';
  static const products = '/products';
  static const categories = '/products/categories';
  static const login = '/auth/login';

  static String product(int id) => '$products/$id';

  static String productsInCategory(String category) =>
      '$products/category/${Uri.encodeComponent(category)}';
}
