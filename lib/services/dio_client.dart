import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_config.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  late final Dio _dio;

  factory DioClient() {
    return _instance;
  }

  DioClient._internal() {
    final url = ApiConfig.baseUrl;
    print('🏗️ [DioClient] Initializing with baseUrl: $url');
    _dio = Dio(
      BaseOptions(
        baseUrl: url,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          print(
              '🌐 [Dio] Request: ${options.method} ${options.baseUrl}${options.path}');
          if (options.data != null) {
            print('📦 [Dio] Request Data: ${options.data}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print(
              '✅ [Dio] Response [${response.statusCode}]: ${response.requestOptions.path}');
          print('📄 [Dio] Response Data: ${response.data}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          print('❌ [Dio] Error [${e.response?.statusCode}]: ${e.message}');
          if (e.response?.data != null) {
            print('📄 [Dio] Error Data: ${e.response?.data}');
          }
          return handler.next(e);
        },
      ),
    );
  }

  Dio get dio => _dio;
}
