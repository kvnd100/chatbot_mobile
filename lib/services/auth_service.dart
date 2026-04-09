import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';

const _baseUrl = 'http://localhost:3000';
const _tokenKey = 'auth_token';

class AuthService {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  AuthService()
      : _dio = Dio(BaseOptions(baseUrl: _baseUrl)),
        _storage = const FlutterSecureStorage();

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<void> _saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<void> clearToken() => _storage.delete(key: _tokenKey);

  Future<({String token, User user})> login(
      String email, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    final token = response.data['access_token'] as String;
    final user = User.fromJson(response.data['user'] as Map<String, dynamic>);
    await _saveToken(token);
    return (token: token, user: user);
  }

  Future<void> register(
      String username, String email, String password) async {
    await _dio.post('/auth/register', data: {
      'username': username,
      'email': email,
      'password': password,
    });
  }
}
