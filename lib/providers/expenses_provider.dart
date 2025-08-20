import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:expense_savings_tracker/models/expense.dart';
import 'package:expense_savings_tracker/providers/auth_provider.dart';

const String kBaseUrl = String.fromEnvironment('API_BASE_URL',
    defaultValue: 'https://expense-tracker.com/api');

class ExpensesProvider extends ChangeNotifier {
  ExpensesProvider(this._authProvider);

  final List<Expense> _expenses = <Expense>[];
  AuthProvider? _authProvider;
  bool _isLoading = false;
  String? _error;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get totalExpense => _expenses.fold(0.0, (sum, e) => sum + e.amount);

  double get thisMonthExpense {
    final DateTime now = DateTime.now();
    return _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get dailyAverage {
    if (_expenses.isEmpty) return 0.0;
    final Map<DateTime, double> byDay = <DateTime, double>{};
    for (final Expense e in _expenses) {
      final DateTime key = DateTime(e.date.year, e.date.month, e.date.day);
      byDay.update(key, (v) => v + e.amount, ifAbsent: () => e.amount);
    }
    if (byDay.isEmpty) return 0.0;
    final double total = byDay.values.fold(0.0, (s, v) => s + v);
    return total / byDay.length;
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void updateAuth(AuthProvider? auth) {
    _authProvider = auth;
  }

  Future<void> fetchExpenses() async {
    print('🔍 Starting fetchExpenses...');

    final String? token = _authProvider?.token;
    if (token == null) {
      print('❌ No token available');
      _error = 'Not authenticated';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final Uri url = Uri.parse('$kBaseUrl/expenses');
      print('🌐 Making request to: $url');

      final http.Response res = await http.get(url,
          headers: <String, String>{'Authorization': 'Bearer $token'});

      print('📡 Response status: ${res.statusCode}');
      print('📄 Response body length: ${res.body.length}');

      if (res.statusCode >= 200 && res.statusCode < 300) {
        print('✅ Success response received');

        final Map<String, dynamic> jsonBody =
            jsonDecode(res.body) as Map<String, dynamic>;

        print('🗂️  JSON keys: ${jsonBody.keys.toList()}');

        final List<dynamic> list =
            (jsonBody['expenses'] as List<dynamic>? ?? <dynamic>[]);

        print('📋 Raw list length: ${list.length}');
        if (list.isNotEmpty) {
          print('📋 First item structure: ${list.first}');
          print('📋 First item type: ${list.first.runtimeType}');
        }

        _expenses.clear();

        int successCount = 0;
        for (int i = 0; i < list.length; i++) {
          try {
            final dynamic item = list[i];
            print('🔄 Processing item $i: $item');

            final Map<String, dynamic> m = item as Map<String, dynamic>;

            // Parse amount
            final dynamic amountValue = m['amount'];
            final double amount;
            if (amountValue is String) {
              amount = double.parse(amountValue);
            } else {
              amount = (amountValue as num).toDouble();
            }

            // Parse description
            final String description = m['description']?.toString() ?? '';

            // Parse category
            final String category;
            if (m['category'] is Map) {
              category = (m['category']['name'] as String? ?? 'Unknown');
            } else {
              category = m['category']?.toString() ?? 'Unknown';
            }

            // Parse payment method
            final String paymentMethod =
                m['paymentMethod']?.toString() ?? 'Unknown';

            // Parse date
            final String dateString = m['date']?.toString() ?? '';
            DateTime date;
            try {
              date = DateTime.parse(dateString);
            } catch (e) {
              print(
                  '⚠️  Date parsing failed for "$dateString", using current date');
              date = DateTime.now();
            }

            final int id = (() {
              final dynamic v = m['id'];
              if (v is int) return v;
              if (v is num) return v.toInt();
              if (v is String) return int.tryParse(v) ?? 0;
              return 0;
            })();

            final expense = Expense(
              id: id,
              amount: amount,
              description: description,
              category: category,
              paymentMethod: paymentMethod,
              date: date,
            );

            _expenses.add(expense);
            successCount++;

            print(
                '✅ Successfully added expense: ${expense.description} - \$${expense.amount}');
          } catch (e, stackTrace) {
            print('❌ Error parsing expense at index $i: $e');
            print('📄 Item data: ${list[i]}');
            print('📍 Stack trace: $stackTrace');
            // Continue processing other items
          }
        }

        print(
            '🎯 Successfully loaded $successCount out of ${list.length} expenses');
        print('💾 Total expenses in memory: ${_expenses.length}');

        _error = null;
      } else {
        print('❌ HTTP Error: ${res.statusCode}');
        print('📄 Error response body: ${res.body}');
        _error = 'Failed to fetch expenses: ${res.statusCode}';
        throw Exception('Failed to fetch expenses');
      }
    } catch (e, stackTrace) {
      print('💥 Exception in fetchExpenses: $e');
      print('📍 Stack trace: $stackTrace');
      _error = e.toString();
    } finally {
      _isLoading = false;
      print('🔔 Notifying listeners...');
      notifyListeners();
      print(
          '✅ fetchExpenses completed. Final expense count: ${_expenses.length}');
    }
  }

  Future<void> createExpense({
    required double amount,
    required int categoryId,
    required String description,
    required String paymentMethod,
    required DateTime date,
  }) async {
    print('🆕 Creating expense: $description - \$${amount}');

    final String? token = _authProvider?.token;
    if (token == null) throw Exception('Not authenticated');

    final Uri url = Uri.parse('$kBaseUrl/expenses');
    final Map<String, dynamic> payload = <String, dynamic>{
      'amount': amount,
      'category_id': categoryId,
      'description': description,
      'payment_method': paymentMethod,
      'date': date.toIso8601String().substring(0, 10),
    };

    print('📤 Sending payload: $payload');

    final http.Response res = await http.post(
      url,
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    );

    print('📡 Create expense response: ${res.statusCode}');

    if (res.statusCode >= 200 && res.statusCode < 300) {
      print('✅ Expense created successfully, refreshing list...');
      await fetchExpenses();
    } else {
      print('❌ Failed to create expense: ${res.body}');
      final Map<String, dynamic> body =
          jsonDecode(res.body) as Map<String, dynamic>;
      throw Exception(body['message'] ?? 'Failed to create expense');
    }
  }

  Future<void> deleteExpense(int id) async {
    final String? token = _authProvider?.token;
    if (token == null) throw Exception('Not authenticated');
    final Uri url = Uri.parse('$kBaseUrl/expenses/$id');
    final http.Response res = await http.delete(
      url,
      headers: <String, String>{'Authorization': 'Bearer $token'},
    );
    if (res.statusCode >= 200 && res.statusCode < 300) {
      _expenses.removeWhere((Expense e) => e.id == id);
      notifyListeners();
    } else {
      throw Exception('Failed to delete expense');
    }
  }

  Future<void> updateExpense({
    required int id,
    required double amount,
    required int categoryId,
    required String description,
    required String paymentMethod,
    required DateTime date,
  }) async {
    final String? token = _authProvider?.token;
    if (token == null) throw Exception('Not authenticated');
    final Uri url = Uri.parse('$kBaseUrl/expenses/$id');
    final Map<String, dynamic> payload = <String, dynamic>{
      'amount': amount,
      'category_id': categoryId,
      'description': description,
      'payment_method': paymentMethod,
      'date': date.toIso8601String().substring(0, 10),
    };
    final http.Response res = await http.put(
      url,
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    );
    if (res.statusCode >= 200 && res.statusCode < 300) {
      await fetchExpenses();
    } else {
      throw Exception('Failed to update expense');
    }
  }
}
