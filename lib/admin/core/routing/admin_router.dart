import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/screens/admin_login_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/categories/screens/categories_screen.dart';
import '../../features/topics/screens/topics_screen.dart';
import '../../features/items/screens/items_screen.dart';
import '../../features/items/screens/item_form_screen.dart';
import '../../features/submissions/screens/submissions_screen.dart';
import '../../features/users/screens/users_screen.dart';
import '../../features/import/screens/csv_import_screen.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../layout/admin_shell.dart';
import 'admin_routes.dart';

final adminRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<bool>(false);

  ref.listen(authStateProvider, (_, next) {
    authNotifier.value = next.valueOrNull != null;
  });

  return GoRouter(
    initialLocation: AdminRoutes.dashboard,
    refreshListenable: authNotifier,
    redirect: (context, state) {
      // TODO: re-enable auth guard once Firebase is initialized
      // final loggedIn = authNotifier.value;
      // final onLogin = state.matchedLocation == AdminRoutes.login;
      // if (!loggedIn && !onLogin) return AdminRoutes.login;
      // if (loggedIn && onLogin) return AdminRoutes.dashboard;
      return null; // bypass auth for local dev with mock data
    },
    routes: [
      GoRoute(
        path: AdminRoutes.login,
        builder: (_, __) => const AdminLoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: AdminRoutes.dashboard,
            builder: (_, __) => const DashboardScreen(),
          ),
          GoRoute(
            path: AdminRoutes.categories,
            builder: (_, __) => const CategoriesScreen(),
          ),
          GoRoute(
            path: AdminRoutes.topics,
            builder: (_, state) => TopicsScreen(
              categoryId: state.pathParameters['categoryId']!,
            ),
          ),
          GoRoute(
            path: AdminRoutes.items,
            builder: (_, state) => ItemsScreen(
              categoryId: state.pathParameters['categoryId']!,
              topicId: state.pathParameters['topicId']!,
            ),
          ),
          GoRoute(
            path: AdminRoutes.itemForm,
            builder: (_, state) => ItemFormScreen(
              categoryId: state.pathParameters['categoryId']!,
              topicId: state.pathParameters['topicId']!,
            ),
          ),
          GoRoute(
            path: AdminRoutes.itemEdit,
            builder: (_, state) => ItemFormScreen(
              categoryId: state.pathParameters['categoryId']!,
              topicId: state.pathParameters['topicId']!,
              itemId: state.pathParameters['itemId'],
            ),
          ),
          GoRoute(
            path: AdminRoutes.submissions,
            builder: (_, __) => const SubmissionsScreen(),
          ),
          GoRoute(
            path: AdminRoutes.users,
            builder: (_, __) => const UsersScreen(),
          ),
          GoRoute(
            path: AdminRoutes.csvImport,
            builder: (_, __) => const CsvImportScreen(),
          ),
        ],
      ),
    ],
  );
});
