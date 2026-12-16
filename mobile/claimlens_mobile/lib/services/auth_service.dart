// File purpose: Calls the sign-in, profile, and sign-out endpoints and saves the returned session.

import '../models/user_profile.dart';
import 'api_client.dart';

// Defines the auth service used in this part of the app.
class AuthService {
  const AuthService(this.client);
  final ApiClient client;

  // Ask the API to sign in, save its tokens, and read the returned user profile.
  Future<UserProfile> login(String email, String password) async {
    final response = await client.dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email.trim(), 'password': password},
    );
    final data = response.data!;
    await client.saveSession(
      data['access_token'] as String,
      data['refresh_token'] as String,
    );
    return UserProfile.fromJson(data['user'] as Map<String, dynamic>);
  }

  // Fetch the signed-in user's current saved profile.
  Future<UserProfile> profile() async {
    final response = await client.dio.get<Map<String, dynamic>>('/profile');
    return UserProfile.fromJson(response.data!);
  }

  // Sign out and remove the local session even when the connection fails.
  Future<void> logout() async {
    try {
      await client.dio.post<void>('/auth/logout');
    } finally {
      await client.clearSession();
    }
  }
}
