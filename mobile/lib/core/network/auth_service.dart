import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

/// Manages token persistence and the logged-in user snapshot.
/// Single source of truth for auth state — used by ApiClient and controllers.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _storage = const FlutterSecureStorage();

  // ── Tokens ──────────────────────────────────────────────────────────────────

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: AppConstants.tokenKey, value: accessToken),
      _storage.write(key: AppConstants.refreshKey, value: refreshToken),
    ]);
  }

  Future<String?> getAccessToken() =>
      _storage.read(key: AppConstants.tokenKey);

  Future<String?> getRefreshToken() =>
      _storage.read(key: AppConstants.refreshKey);

  // ── User snapshot ────────────────────────────────────────────────────────────

  /// Persists a lightweight user map  { id, name, email, avatarUrl }
  Future<void> saveUser(Map<String, dynamic> userJson) =>
      _storage.write(key: AppConstants.userKey, value: jsonEncode(userJson));

  Future<Map<String, dynamic>?> getUser() async {
    final raw = await _storage.read(key: AppConstants.userKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  // ── Auth state ───────────────────────────────────────────────────────────────

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Wipes everything — called on logout or 401 refresh failure.
  Future<void> clearAll() => _storage.deleteAll();
}
