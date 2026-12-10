import 'package:dio/dio.dart';

class FakeStoreService {
  FakeStoreService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://fakestoreapi.com',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
            ),
          );

  final Dio _dio;

  Future<List<dynamic>> getProducts() async {
    final response = await _dio.get('/products');
    return response.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> getProduct(int id) async {
    final response = await _dio.get('/products/$id');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<dynamic>> getCategories() async {
    final response = await _dio.get('/products/categories');
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getCategoryProducts(String category) async {
    final response = await _dio.get('/products/category/$category');
    return response.data as List<dynamic>;
  }
}
