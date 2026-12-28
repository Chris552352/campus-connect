import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'session.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class Api {
  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    bool auth = true,
  }) async {
    final response = await http.post(
      Uri.parse('$apiBase$path'),
      headers: _headers(auth),
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  static Future<dynamic> get(String path) async {
    final response = await http.get(
      Uri.parse('$apiBase$path'),
      headers: _headers(true),
    );
    return _decode(response);
  }

  static Map<String, String> _headers(bool auth) {
    return {
      'Content-Type': 'application/json',
      if (auth && Session.token != null) 'Authorization': 'Bearer ${Session.token}',
    };
  }

  static dynamic _decode(http.Response response) {
    final dynamic data = response.body.isEmpty ? {} : jsonDecode(response.body);
    if (response.statusCode >= 400) {
      final message = data is Map && data['error'] is String
          ? data['error'] as String
          : 'Request failed (${response.statusCode})';
      throw ApiException(message);
    }
    return data;
  }
}
