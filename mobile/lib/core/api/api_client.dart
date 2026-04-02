import 'package:dio/dio.dart';
import '../storage/token_storage.dart';

class ApiClient {
  final Dio dio;
  final TokenStorage tokenStorage;
  final Future<void> Function()? onLogout;

  static String get baseUrl {
    // For Physical Device (vivo 1938), use your computer's IP:
    return 'http://192.168.1.9:3000';

    /*
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:3000';
    } catch (_) {}
    return 'http://localhost:3000';
    */
  }

  ApiClient({required this.tokenStorage, this.onLogout})
      : dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        )) {
    // Logger for debugging network calls
    dio.interceptors.add(LogInterceptor(
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenStorage.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            final refreshToken = await tokenStorage.getRefreshToken();
            if (refreshToken != null) {
              try {
                // Attempt to refresh token
                final response = await Dio().post(
                  '$baseUrl/auth/refresh',
                  data: {'refreshToken': refreshToken},
                );

                if (response.statusCode == 200) {
                  final newAccessToken = response.data['accessToken'];
                  final newRefreshToken = response.data['refreshToken'];

                  await tokenStorage.saveTokens(
                    access: newAccessToken,
                    refresh: newRefreshToken,
                  );

                  // Retry the original request
                  final options = e.requestOptions;
                  options.headers['Authorization'] = 'Bearer $newAccessToken';
                  final retryResponse = await dio.fetch(options);
                  return handler.resolve(retryResponse);
                }
              } catch (refreshError) {
                // If refresh fails, log out the user
                await tokenStorage.clearTokens();
                onLogout?.call();
              }
            } else {
              // No refresh token available, log out
              onLogout?.call();
            }
          }
          return handler.next(e);
        },
      ),
    );
  }
}
