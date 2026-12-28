import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Session {
  static const _tokenKey = 'token';
  static const _userKey = 'user';

  static String? token;
  static Map<String, dynamic>? user;

  static String? get userId => user?['id'] as String?;

  static Future<void> save({
    required String token,
    required Map<String, dynamic> user,
  }) async {
    Session.token = token;
    Session.user = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user));
  }

  static Future<bool> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(_tokenKey);
    final savedUser = prefs.getString(_userKey);
    if (savedToken == null || savedUser == null) {
      return false;
    }
    token = savedToken;
    user = jsonDecode(savedUser) as Map<String, dynamic>;
    return true;
  }
}
