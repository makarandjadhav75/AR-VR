import 'package:dio/dio.dart';
import '../models/models.dart';
import '../../core/constants/app_constants.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: Duration(milliseconds: AppConstants.connectionTimeout),
      receiveTimeout: Duration(milliseconds: AppConstants.receiveTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
  }

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  Future<List<Product>> getProducts({
    int page = 1,
    int limit = AppConstants.defaultPageSize,
    ProductCategory? category,
    String? search,
    String? sortBy,
    bool? hasARSupport,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (category != null) queryParams['category'] = category.name;
      if (search != null) queryParams['search'] = search;
      if (sortBy != null) queryParams['sort_by'] = sortBy;
      if (hasARSupport != null) queryParams['has_ar'] = hasARSupport;

      final response =
          await _dio.get('/products', queryParameters: queryParams);
      final List<dynamic> data = response.data['data'];
      return data.map((json) => Product.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Product> getProductById(String id) async {
    try {
      final response = await _dio.get('/products/$id');
      return Product.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Product>> getRelatedProducts(String productId) async {
    try {
      final response = await _dio.get('/products/$productId/related');
      final List<dynamic> data = response.data['data'];
      return data.map((json) => Product.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<ProductCategory>> getCategories() async {
    try {
      final response = await _dio.get('/categories');
      final List<dynamic> data = response.data['data'];
      return data
          .map((name) => ProductCategory.values.firstWhere(
                (e) => e.name == name,
                orElse: () => ProductCategory.furniture,
              ))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> trackARView(
    String productId, {
    required Duration viewDuration,
    required bool placedInScene,
    required bool snapshotTaken,
  }) async {
    try {
      await _dio.post('/analytics/ar-view', data: {
        'product_id': productId,
        'view_duration_ms': viewDuration.inMilliseconds,
        'placed_in_scene': placedInScene,
        'snapshot_taken': snapshotTaken,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } on DioException {
      // Silently fail for analytics
    }
  }

  Future<void> trackProductView(String productId) async {
    try {
      await _dio.post('/analytics/product-view', data: {
        'product_id': productId,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } on DioException {
      // Silently fail for analytics
    }
  }

  Exception _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Connection timeout. Please try again.');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'] ?? 'An error occurred';
        if (statusCode == 401) {
          return Exception('Unauthorized. Please login again.');
        } else if (statusCode == 404) {
          return Exception('Resource not found.');
        } else if (statusCode == 500) {
          return Exception('Server error. Please try again later.');
        }
        return Exception(message);
      case DioExceptionType.cancel:
        return Exception('Request cancelled.');
      default:
        return Exception('Network error. Please check your connection.');
    }
  }
}
