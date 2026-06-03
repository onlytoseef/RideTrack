import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridetrack/models/api_user.dart';
import 'package:ridetrack/services/api_client.dart';

class AuthService {
  AuthService(this.client);

  final ApiClient client;

  Future<(String token, ApiUser user)> login({
    required String email,
    required String password,
  }) async {
    final payload = await client.post('/api/auth/login', {
      'email': email,
      'password': password,
    });

    final data = payload['data'] as Map<String, dynamic>;
    return (
      data['token']?.toString() ?? '',
      ApiUser.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<(String token, ApiUser user)> signup({
    required String name,
    required String email,
    required String password,
    String role = 'passenger',
  }) async {
    final payload = await client.post('/api/auth/signup', {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
    });

    final data = payload['data'] as Map<String, dynamic>;
    return (
      data['token']?.toString() ?? '',
      ApiUser.fromJson(data['user'] as Map<String, dynamic>),
    );
  }
}

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.read(apiClientProvider)),
);
