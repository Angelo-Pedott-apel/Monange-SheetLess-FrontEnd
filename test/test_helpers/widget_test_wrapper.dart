import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:anual_project_2026/providers/auth_provider.dart';
import 'package:anual_project_2026/providers/group_provider.dart';
import 'package:anual_project_2026/providers/categories_provider.dart';
import 'package:anual_project_2026/providers/payment_methods_provider.dart';
import 'package:anual_project_2026/providers/transactions_provider.dart';

/// Wrapper that provides all necessary providers for widget tests
/// Use this for testing widgets that require providers (especially ScreenScaffold/TopBar)
Widget createTestApp({
  required Widget child,
  AuthProvider? authProvider,
  GroupProvider? groupProvider,
  CategoriesProvider? categoriesProvider,
  PaymentMethodsProvider? paymentMethodsProvider,
  TransactionsProvider? transactionsProvider,
}) {
  return MaterialApp(
    home: MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(
          value: authProvider ?? AuthProvider(),
        ),
        ChangeNotifierProvider<GroupProvider>.value(
          value: groupProvider ?? GroupProvider(),
        ),
        ChangeNotifierProvider<CategoriesProvider>.value(
          value: categoriesProvider ?? CategoriesProvider(),
        ),
        ChangeNotifierProvider<PaymentMethodsProvider>.value(
          value: paymentMethodsProvider ?? PaymentMethodsProvider(),
        ),
        ChangeNotifierProvider<TransactionsProvider>.value(
          value: transactionsProvider ?? TransactionsProvider(),
        ),
      ],
      child: child,
    ),
  );
}
