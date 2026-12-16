// File purpose: Keeps track of sign-in, the current user, the app lock, and account changes.

import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../models/user_profile.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/push_service.dart';
import 'package:local_auth/local_auth.dart';

// Defines the auth provider used in this part of the app.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this.client) : service = AuthService(client) {
    client.onSessionExpired = () {
      user = null;
      notifyListeners();
    };
  }
  final ApiClient client;
  final AuthService service;

  UserProfile? user;
  bool initialising = true;
  bool busy = false;
  String? error;

  bool get authenticated => user != null;
  bool locked = false;
  DateTime lastActivity = DateTime.now();
  // Remember the latest user activity so the idle lock timer can reset.
  void touch() {
    if (!locked) lastActivity = DateTime.now();
  }

  // Hide the signed-in workspace until the user unlocks it.
  void lock() {
    if (user != null && !locked) {
      locked = true;
      notifyListeners();
    }
  }

  // Check the entered password before showing the locked workspace again.
  Future<void> unlock(String password) async {
    await client.dio
        .post<dynamic>('/profile/unlock', data: {'password': password});
    locked = false;
    lastActivity = DateTime.now();
    notifyListeners();
  }

  // Ask Android to verify the device owner, then recheck the app profile.
  Future<bool> unlockWithDevice() async {
    final local = LocalAuthentication();
    if (!await local.isDeviceSupported()) {
      throw Exception(
          'Device authentication is unavailable. Use your password instead.');
    }
    if (!await local.authenticate(
        localizedReason: 'Unlock your ClaimLens workspace',
        persistAcrossBackgrounding: true)) {
      return false;
    }
    // Device authentication unlocks the local view. Server authorization and
    // active-account checks still run on every API request.
    await reloadProfile();
    locked = false;
    lastActivity = DateTime.now();
    notifyListeners();
    return true;
  }

  // Reload the saved account, refreshing its session token when requested.
  Future<void> reloadProfile({bool refreshToken = false}) async {
    if (refreshToken && !await client.refreshSession()) {
      throw Exception('Sign in again to refresh your session.');
    }
    user = await service.profile();
    notifyListeners();
  }

  // Send the changed account details and update the profile shown by the app.
  Future<void> updateProfile(Map<String, dynamic> values) async {
    final response =
        await client.dio.put<Map<String, dynamic>>('/profile', data: values);
    user = UserProfile.fromJson(response.data!);
    notifyListeners();
  }

  // Send the old and new passwords, then save the replacement session.
  Future<void> changePassword(String current, String password) async {
    final response = await client.dio.post<Map<String, dynamic>>(
        '/profile/password',
        data: {'current_password': current, 'new_password': password});
    final data = response.data!;
    await client.saveSession(
        data['access_token'] as String, data['refresh_token'] as String);
    user = await service.profile();
    notifyListeners();
  }

  // Clear the last account error and refresh the listening screens.
  void clearError() {
    error = null;
    notifyListeners();
  }

  // Restore a saved session and profile, keeping temporary network errors available for retry.
  Future<void> initialise() async {
    initialising = true;
    error = null;
    notifyListeners();
    await client.initialise();
    if (client.hasSession) {
      try {
        user = await service.profile();
        locked = user?.isClient == false;
      } catch (exception) {
        final status =
            exception is DioException ? exception.response?.statusCode : null;
        if ([400, 401, 403, 404].contains(status)) {
          await client.clearSession();
        }
        error = readableApiError(exception);
      }
    }
    initialising = false;
    notifyListeners();
  }

  // Send the sign-in details and update the account or display the returned error.
  Future<bool> login(String email, String password) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      user = await service.login(email, password);
      locked = false;
      lastActivity = DateTime.now();
      return true;
    } catch (exception) {
      error = readableApiError(exception);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  // Sign out and remove the local session even when the connection fails.
  Future<void> logout() async {
    busy = true;
    notifyListeners();
    try {
      await PushService.unregister(client);
      await service.logout();
    } catch (_) {/* Local sign-out must work without a connection. */} finally {
      user = null;
      locked = false;
      busy = false;
      notifyListeners();
    }
  }

  // Check the replacement server and reset the account state for that connection.
  Future<void> changeServer(String value) async {
    await client.configureServer(value);
    user = null;
    locked = false;
    error = null;
    notifyListeners();
  }
}
