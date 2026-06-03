import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridetrack/models/api_user.dart';
import 'package:ridetrack/services/auth_service.dart';

class AuthState {
  final bool isLoading;
  final ApiUser? user;
  final String? token;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.user,
    this.token,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    ApiUser? user,
    String? token,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      token: token ?? this.token,
      error: error,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._authService) : super(const AuthState());

  final AuthService _authService;

  Future<ApiUser?> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _authService.login(email: email, password: password);
      state = state.copyWith(
        isLoading: false,
        token: result.$1,
        user: result.$2,
      );
      return result.$2;
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
      return null;
    }
  }

  Future<ApiUser?> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _authService.signup(
        name: name,
        email: email,
        password: password,
      );
      state = state.copyWith(
        isLoading: false,
        token: result.$1,
        user: result.$2,
      );
      return result.$2;
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
      return null;
    }
  }

  void logout() {
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref.read(authServiceProvider)),
);
