import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_session.dart';

class AuthSessionStore {
  static const _tokenKey = 'auth.token';
  static const _expiresAtKey = 'auth.expires_at';
  static const _userNameKey = 'auth.user_name';
  static const _emailKey = 'auth.email';

  Future<AuthSession?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey)?.trim() ?? '';
    if (token.isEmpty) {
      return null;
    }

    return AuthSession(
      token: token,
      expiresAt: prefs.getString(_expiresAtKey),
      userName: prefs.getString(_userNameKey),
      email: prefs.getString(_emailKey),
    );
  }

  Future<void> save(AuthSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, session.token);

    if (session.expiresAt != null && session.expiresAt!.isNotEmpty) {
      await prefs.setString(_expiresAtKey, session.expiresAt!);
    } else {
      await prefs.remove(_expiresAtKey);
    }

    if (session.userName != null && session.userName!.isNotEmpty) {
      await prefs.setString(_userNameKey, session.userName!);
    } else {
      await prefs.remove(_userNameKey);
    }

    if (session.email != null && session.email!.isNotEmpty) {
      await prefs.setString(_emailKey, session.email!);
    } else {
      await prefs.remove(_emailKey);
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_expiresAtKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_emailKey);
  }
}
