import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:expense_savings_tracker/models/category.dart' as model;
import 'package:expense_savings_tracker/providers/auth_provider.dart';

const String kBaseUrl = String.fromEnvironment('API_BASE_URL',
    defaultValue: 'https://expense-tracker.com/api');

class CategoriesProvider extends ChangeNotifier {
  CategoriesProvider(this._authProvider);

  final List<model.Category> _categories = <model.Category>[];
  AuthProvider? _authProvider;

  List<model.Category> get categories =>
      List<model.Category>.unmodifiable(_categories);

  void updateAuth(AuthProvider? auth) {
    _authProvider = auth;
    final String? token = _authProvider?.token;
    if (token != null && token.isNotEmpty) {
      // ignore: discarded_futures
      fetchCategories();
    }
  }

  Future<void> fetchCategories() async {
    final String? token = _authProvider?.token;
    if (token == null) return;
    final Uri url = Uri.parse('$kBaseUrl/categories');
    final http.Response res = await http
        .get(url, headers: <String, String>{'Authorization': 'Bearer $token'});
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final Map<String, dynamic> jsonBody =
          jsonDecode(res.body) as Map<String, dynamic>;
      final List<dynamic> list =
          (jsonBody['categories'] as List<dynamic>? ?? <dynamic>[]);
      _categories
        ..clear()
        ..addAll(list.map(
            (dynamic e) => model.Category.fromJson(e as Map<String, dynamic>)));
      notifyListeners();
    } else {
      throw Exception('Failed to fetch categories');
    }
  }
}
