import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String kBaseUrl = String.fromEnvironment('API_BASE_URL',
    defaultValue: 'https://expense-tracker.com/api');

class AuthProvider extends ChangeNotifier {
  String? _token;
  Map<String, dynamic>? _user;
  bool _loading = false;
  bool _hydrated = false;

  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get isLoading => _loading;
  bool get hydrated => _hydrated;

  Future<void> loadSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    final String? userJson = prefs.getString('auth_user');
    if (userJson != null) {
      _user = jsonDecode(userJson) as Map<String, dynamic>;
    }
    _hydrated = true;
    notifyListeners();
  }

  Future<void> _persistSession(String token, Map<String, dynamic> user) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('auth_user', jsonEncode(user));
  }

  Future<void> register(
      {required String name,
      required String email,
      required String password}) async {
    _loading = true;
    notifyListeners();
    final Uri url = Uri.parse('$kBaseUrl/register');
    final http.Response res = await http.post(
      url,
      headers: <String, String>{'Content-Type': 'application/json'},
      body: jsonEncode(<String, dynamic>{
        'name': name,
        'email': email,
        'password': password
      }),
    );
    final Map<String, dynamic> body =
        jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 200 &&
        res.statusCode < 300 &&
        body['status'] == 'success') {
      _token = body['token'] as String?;
      _user = body['user'] as Map<String, dynamic>?;
      if (_token != null && _user != null) {
        await _persistSession(_token!, _user!);
      }
    } else {
      throw Exception(body['message'] ?? 'Registration failed');
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> login({required String email, required String password}) async {
    _loading = true;
    notifyListeners();
    final Uri url = Uri.parse('$kBaseUrl/login');
    final http.Response res = await http.post(
      url,
      headers: <String, String>{'Content-Type': 'application/json'},
      body: jsonEncode(<String, dynamic>{'email': email, 'password': password}),
    );
    final Map<String, dynamic> body =
        jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 200 &&
        res.statusCode < 300 &&
        body['status'] == 'success') {
      _token = body['token'] as String?;
      _user = body['user'] as Map<String, dynamic>?;
      if (_token != null && _user != null) {
        await _persistSession(_token!, _user!);
      }
    } else {
      throw Exception(body['message'] ?? 'Login failed');
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    if (_token != null) {
      try {
        final Uri url = Uri.parse('$kBaseUrl/logout');
        await http.post(url,
            headers: <String, String>{'Authorization': 'Bearer $_token'});
      } catch (_) {}
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('auth_user');
    _token = null;
    _user = null;
    notifyListeners();
  }
}
