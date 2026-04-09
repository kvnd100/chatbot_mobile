import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthState {
  final User? user;
  final String? token;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.token,
    this.isLoading = false,
    this.error,
  });

  bool get isAuthenticated => token != null && user != null;

  AuthState copyWith({
    User? user,
    String? token,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool clearAuth = false,
  }) {
    return AuthState(
      user: clearAuth ? null : (user ?? this.user),
      token: clearAuth ? null : (token ?? this.token),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState()) {
    _tryRestoreSession();
  }

  Future<void> _tryRestoreSession() async {
    // We only have the token in storage; user info requires a profile endpoint
    // For now just clear — user must log in again after app restart
    final token = await _authService.getToken();
    if (token != null) {
      // Token exists but we have no user object cached — treat as logged out
      // until a /me endpoint is available
      await _authService.clearToken();
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _authService.login(email, password);
      state = AuthState(user: result.user, token: result.token);
    } on Exception catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _extractMessage(e),
      );
    }
  }

  Future<bool> register(
      String username, String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authService.register(username, email, password);
      state = state.copyWith(isLoading: false);
      return true;
    } on Exception catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _extractMessage(e),
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.clearToken();
    state = const AuthState();
  }

  String _extractMessage(Exception e) {
    if (e is DioException) {
      final msg = e.response?.data?['message'];
      if (msg is String) return msg;
    }
    return e.toString().replaceFirst('Exception: ', '');
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authServiceProvider));
});
