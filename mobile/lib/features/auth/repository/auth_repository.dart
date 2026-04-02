import '../../../core/api/api_client.dart';
import '../models/user_token.dart';

class AuthRepository {
  final ApiClient apiClient;

  AuthRepository({required this.apiClient});

  Future<UserToken> login(String email, String password) async {
    final response = await apiClient.dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    
    final data = response.data;
    return UserToken(
      id: data['user']['id'],
      email: data['user']['email'],
      accessToken: data['accessToken'],
      refreshToken: data['refreshToken'],
    );
  }

  Future<UserToken> register(String email, String password) async {
    final response = await apiClient.dio.post(
      '/auth/register',
      data: {'email': email, 'password': password},
    );

    final data = response.data;
    return UserToken(
      id: data['user']['id'],
      email: data['user']['email'],
      accessToken: data['accessToken'],
      refreshToken: data['refreshToken'],
    );
  }

  Future<void> logout() async {
    await apiClient.dio.post('/auth/logout');
  }
}
