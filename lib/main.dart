import 'package:expense_savings_tracker/screens/home.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expense_savings_tracker/providers/expenses_provider.dart';
import 'package:expense_savings_tracker/providers/auth_provider.dart';
import 'package:expense_savings_tracker/providers/categories_provider.dart';
import 'package:expense_savings_tracker/screens/login.dart';
import 'package:provider/single_child_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider()..loadSession(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ExpensesProvider>(
          create: (BuildContext ctx) =>
              ExpensesProvider(ctx.read<AuthProvider>()),
          update:
              (BuildContext ctx, AuthProvider auth, ExpensesProvider? prev) {
            final ExpensesProvider prov = prev ?? ExpensesProvider(auth);
            prov.updateAuth(auth);
            return prov;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, CategoriesProvider>(
          create: (BuildContext ctx) =>
              CategoriesProvider(ctx.read<AuthProvider>()),
          update:
              (BuildContext ctx, AuthProvider auth, CategoriesProvider? prev) {
            final CategoriesProvider prov = prev ?? CategoriesProvider(auth);
            prov.updateAuth(auth);
            return prov;
          },
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (BuildContext context, AuthProvider auth, _) {
          if (!auth.hydrated) {
            return const MaterialApp(
              debugShowCheckedModeBanner: false,
              home: Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
            );
          }
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Expense and savings tracker',
            home: auth.isAuthenticated ? const HomePage() : const LoginPage(),
          );
        },
      ),
    );
  }
}
