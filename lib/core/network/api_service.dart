import 'api_client.dart';
import 'api_endpoints.dart';

class ApiService {
  ApiService(this.client);

  final ApiClient client;

  Future<List<Map<String, dynamic>>> fetchProducts() async =>
      _asMapList(await client.get(ApiEndpoints.products));

  Future<Map<String, dynamic>> fetchProduct(int id) async =>
      _asMap(await client.get(ApiEndpoints.product(id)));

  Future<List<String>> fetchCategories() async {
    final response = await client.get(ApiEndpoints.categories);
    if (response is! List) {
      throw const ApiException('The catalog response was invalid.');
    }
    return response.map((value) => value.toString()).toList();
  }

  Future<List<Map<String, dynamic>>> fetchCategoryProducts(
    String category,
  ) async =>
      _asMapList(await client.get(ApiEndpoints.productsInCategory(category)));

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async => _asMap(
    await client.post(
      ApiEndpoints.login,
      data: {'username': username, 'password': password},
    ),
  );

  List<Map<String, dynamic>> _asMapList(Object? value) {
    if (value is! List) {
      throw const ApiException('The catalog response was invalid.');
    }
    return value.map((item) {
      if (item is! Map) {
        throw const ApiException('The catalog contains invalid data.');
      }
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  Map<String, dynamic> _asMap(Object? value) {
    if (value is! Map) {
      throw const ApiException('The service response was invalid.');
    }
    return Map<String, dynamic>.from(value);
  }
}
