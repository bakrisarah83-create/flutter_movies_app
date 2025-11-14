import 'package:dio/dio.dart';

class ApiService {
  static final Dio _dio = Dio(
    BaseOptions(
      // 🟢 هنا نحط الـ baseUrl الجديد
      baseUrl: 'https://route-movie-apis.vercel.app/',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  static Dio get dio => _dio;

  // Example: GET request
  static Future<Response> get(String endpoint, {Map<String, dynamic>? params}) async {
    try {
      final response = await _dio.get(endpoint, queryParameters: params);
      return response;
    } on DioException catch (e) {
      throw Exception('GET request error: ${e.response?.data ?? e.message}');
    }
  }

  // Example: POST request
  static Future<Response> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(endpoint, data: data);
      return response;
    } on DioException catch (e) {
      throw Exception('POST request error: ${e.response?.data ?? e.message}');
    }
  }

  // Example: PATCH request
  static Future<Response> patch(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch(endpoint, data: data);
      return response;
    } on DioException catch (e) {
      throw Exception('PATCH request error: ${e.response?.data ?? e.message}');
    }
  }
}
