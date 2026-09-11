import 'package:dio/dio.dart';

/// Centralized Dio HTTP client for LEGION
class ApiClient {
  static const String defaultBaseUrl = 'http://10.0.2.2:3000'; // Standard Android emulator localhost

  final Dio dio;

  ApiClient({String baseUrl = defaultBaseUrl})
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add any common token or tracing headers here
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          // Centralized error translation
          return handler.next(error);
        },
      ),
    );
  }

  /// Update base URL at runtime (e.g. for officer connecting to local Wi-Fi or testing)
  void setBaseUrl(String newUrl) {
    dio.options.baseUrl = newUrl;
  }
}
