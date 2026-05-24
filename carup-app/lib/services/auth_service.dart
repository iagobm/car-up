import '../models/auth_response.dart';
import 'api_client.dart';

class AuthService {
  AuthService(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.postJson(
      '/api/auth/login',
      {
        'email': email,
        'password': password,
      },
    );

    return AuthResponse.fromJson(response as Map<String, dynamic>);
  }

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.postJson(
      '/api/auth/register',
      {
        'name': name,
        'email': email,
        'password': password,
      },
    );

    return AuthResponse.fromJson(response as Map<String, dynamic>);
  }
}
