import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../models/user_token.dart';
import '../repository/auth_repository.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  return ApiClient(
    tokenStorage: storage,
    onLogout: () async {
      ref.read(authProvider.notifier).logout();
    },
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRepository(apiClient: apiClient);
});

class AuthState {
  final bool isLoading;
  final UserToken? user;
  final String? error;

  AuthState({this.isLoading = false, this.user, this.error});

  AuthState copyWith({bool? isLoading, UserToken? user, String? error}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error ?? this.error,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // In a real app, you might check auth tokens here.
    return AuthState();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);
  TokenStorage get _storage => ref.read(tokenStorageProvider);

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final userToken = await _repository.login(email, password);
      await _storage.saveTokens(
        access: userToken.accessToken,
        refresh: userToken.refreshToken,
      );
      state = state.copyWith(isLoading: false, user: userToken);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _mapError(e));
    }
  }

  Future<void> register(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final userToken = await _repository.register(email, password);
      await _storage.saveTokens(
        access: userToken.accessToken,
        refresh: userToken.refreshToken,
      );
      state = state.copyWith(isLoading: false, user: userToken);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _mapError(e));
    }
  }

  String _mapError(dynamic e) {
    if (e is DioException) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return 'Connection failed. Please check if the backend is running.';
      }
      final responseData = e.response?.data;
      if (responseData is Map && responseData['error'] != null) {
        return responseData['error'].toString();
      }
      return e.message ?? 'A network error occurred';
    }
    return e.toString();
  }

  Future<void> logout() async {
    await _repository.logout();
    await _storage.clearTokens();
    state = AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
