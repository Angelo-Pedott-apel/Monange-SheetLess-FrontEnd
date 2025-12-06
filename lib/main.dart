import 'package:anual_project_2026/providers/auth_provider.dart';
import 'package:anual_project_2026/providers/categories_provider.dart';
import 'package:anual_project_2026/providers/dashboard_provider.dart';
import 'package:anual_project_2026/providers/group_member_provider.dart';
import 'package:anual_project_2026/providers/group_provider.dart';
import 'package:anual_project_2026/providers/import_provider.dart';
import 'package:anual_project_2026/providers/payment_method_details_provider.dart';
import 'package:anual_project_2026/providers/payment_methods_provider.dart';
import 'package:anual_project_2026/providers/transactions_provider.dart';
import 'package:anual_project_2026/providers/user_provider.dart';
import 'package:anual_project_2026/core/services/api_service.dart';

import 'package:anual_project_2026/screens/categories/categories_screen.dart';
import 'package:anual_project_2026/screens/auth/login_screen.dart';
import 'package:anual_project_2026/screens/auth/register_screen.dart';
import 'package:anual_project_2026/screens/dashboard/dashboard_screen.dart';
import 'package:anual_project_2026/screens/groups/group_member_screen.dart';
import 'package:anual_project_2026/screens/groups/group_screen.dart';
import 'package:anual_project_2026/screens/payment_methods/payment_methods_screen.dart';
import 'package:anual_project_2026/screens/auth/test_landing_screen.dart';
import 'package:anual_project_2026/screens/transactions/transactions_screen.dart';
import 'package:anual_project_2026/screens/transactions/import_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await ApiService.initializeBaseUrl();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => CategoriesProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => GroupProvider()),
        ChangeNotifierProvider(create: (_) => GroupMemberProvider()),
        ChangeNotifierProvider(create: (_) => ImportProvider()),
        ChangeNotifierProvider(create: (_) => PaymentMethodsProvider()),
        ChangeNotifierProvider(create: (_) => PaymentMethodDetailsProvider()),
        ChangeNotifierProvider(create: (_) => TransactionsProvider()),
      ],
      child: Builder(
        builder: (context) {
          final groupProvider = context.read<GroupProvider>();
          final categoriesProvider = context.read<CategoriesProvider>();
          final paymentMethodsProvider = context.read<PaymentMethodsProvider>();
          
          groupProvider.setProviderDependencies(
            categoriesProvider: categoriesProvider,
            paymentMethodsProvider: paymentMethodsProvider,
          );

          WidgetsBinding.instance.addPostFrameCallback((_) {
            groupProvider.initializeIfAuthenticated();
          });

          final auth = context.watch<AuthProvider>();
          final groups = context.watch<GroupProvider>();

          if (auth.isAuthenticated && groups.isLoading && groups.groups.isEmpty) {
            return MaterialApp(
              home: Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text('Loading groups...', style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
            );
          }

          final router = GoRouter(
            initialLocation: '/login',
            refreshListenable: auth,

            redirect: (context, state) {
              final loggedIn = auth.isAuthenticated;
              final loggingIn =
                  state.matchedLocation == '/login' ||
                  state.matchedLocation == '/register';

              if (state.matchedLocation == '/') {
                return loggedIn ? '/landing' : '/login';
              }

              if (!loggedIn && !loggingIn) return '/login';
              if (loggedIn && loggingIn) return '/landing';

              return null;
            },

            routes: [
              GoRoute(
                path: '/',
                redirect: (context, state) =>
                    auth.isAuthenticated ? '/landing' : '/login',
              ),

              GoRoute(
                path: '/login',
                builder: (context, state) => const LoginScreen(),
              ),
              GoRoute(
                path: '/register',
                builder: (context, state) => const RegisterScreen(),
              ),

              GoRoute(
                path: '/landing',
                builder: (context, state) => const TestLandingScreen(),
              ),
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),

              GoRoute(
                path: '/transactions',
                builder: (context, state) => const TransactionsScreen(),
              ),
              GoRoute(
                path: '/categories',
                builder: (context, state) => const CategoriesScreen(),
              ),
              GoRoute(
                path: '/payment-methods',
                builder: (context, state) => const PaymentMethodsScreen(),
              ),

              GoRoute(
                path: '/group-members',
                builder: (context, state) => const GroupMemberScreen(),
              ),
            GoRoute(
              path: '/group',
              builder: (context, state) => const GroupScreen(),
            ),
            GoRoute(
              path: '/import',
              builder: (context, state) => const ImportScreen(),
            ),
          ],
        );          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(useMaterial3: true),
            routerConfig: router,
          );
        },
      ),
    );
  }
}
