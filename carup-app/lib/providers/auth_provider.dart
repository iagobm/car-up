import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_response.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService, this._apiClient);

  static const _tokenKey = 'carup_access_token';
  static const _expiryKey = 'carup_expiry';
  static const _userIdKey = 'carup_user_id';
  static const _userNameKey = 'carup_user_name';
  static const _userEmailKey = 'carup_user_email';

  final AuthService _authService;
  final ApiClient _apiClient;

  AuthUser? _currentUser;
  String? _accessToken;
  DateTime? _expiresAt;
  bool _isBusy = false;
  String? _errorMessage;

  AuthUser? get currentUser => _currentUser;
  bool get isBusy => _isBusy;
  bool get isAuthenticated =>
      _accessToken != null &&
      _accessToken!.isNotEmpty &&
      _expiresAt != null &&
      _expiresAt!.isAfter(DateTime.now());
  String? get errorMessage => _errorMessage;

  Future<void> bootstrap() async {
    final preferences = await SharedPreferences.getInstance();
    final token = preferences.getString(_tokenKey);
    final expiryValue = preferences.getString(_expiryKey);

    if (token == null || expiryValue == null) {
      return;
    }

    final expiry = DateTime.tryParse(expiryValue);
    if (expiry == null || expiry.isBefore(DateTime.now())) {
      await logout();
      return;
    }

    _accessToken = token;
    _expiresAt = expiry;
    _currentUser = AuthUser(
      id: preferences.getString(_userIdKey) ?? '',
      name: preferences.getString(_userNameKey) ?? '',
      email: preferences.getString(_userEmailKey) ?? '',
    );
    _apiClient.setAccessToken(token);
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    return _authenticate(() => _authService.login(email: email, password: password));
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return _authenticate(
      () => _authService.register(name: name, email: email, password: password),
    );
  }

  Future<void> logout() async {
    _currentUser = null;
    _accessToken = null;
    _expiresAt = null;
    _errorMessage = null;
    _apiClient.setAccessToken(null);

    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_tokenKey);
    await preferences.remove(_expiryKey);
    await preferences.remove(_userIdKey);
    await preferences.remove(_userNameKey);
    await preferences.remove(_userEmailKey);

    notifyListeners();
  }

  Future<bool> _authenticate(Future<AuthResponse> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await action();
      _currentUser = response.user;
      _accessToken = response.accessToken;
      _expiresAt = response.expiresAt;
      _apiClient.setAccessToken(response.accessToken);

      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_tokenKey, response.accessToken);
      await preferences.setString(_expiryKey, response.expiresAt.toIso8601String());
      await preferences.setString(_userIdKey, response.user.id);
      await preferences.setString(_userNameKey, response.user.name);
      await preferences.setString(_userEmailKey, response.user.email);

      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
