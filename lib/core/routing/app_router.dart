import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/auth_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_name_screen.dart';
import '../../features/auth/presentation/screens/onboarding_interests_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/home/presentation/screens/home_shell_screen.dart';
import '../../features/categories/presentation/screens/category_detail_screen.dart';
import '../../features/topics/presentation/screens/topic_detail_screen.dart';
import '../../features/items/presentation/screens/item_detail_screen.dart';
import '../../features/custom_items/presentation/screens/custom_item_form_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/paywall/presentation/screens/paywall_screen.dart';

// Route names
class AppRoutes {
  static const splash = '/';
  static const auth = '/auth';
  static const onboardingName = '/onboarding/name';
  static const onboardingInterests = '/onboarding/interests';
  static const home = '/home';
  static const categoryDetail = '/category/:categoryId';
  static const topicDetail = '/category/:categoryId/topic/:topicId';
  static const itemDetail = '/category/:categoryId/topic/:topicId/item/:itemId';
  static const customItemForm = '/custom-item';
  static const editProfile = '/profile/edit';
  static const paywall = '/paywall';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<bool>(false);

  ref.listen(authStateProvider, (_, next) {
    authNotifier.value = next.valueOrNull != null;
  });

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authNotifier,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isLoggedIn = authNotifier.value;
      final loc = state.matchedLocation;
      final isOnSplash = loc == AppRoutes.splash;
      final isOnAuth = loc == AppRoutes.auth;
      final isOnboarding = loc.startsWith('/onboarding');

      if (isOnSplash) return null;
      if (!isLoggedIn && !isOnAuth && !isOnboarding) return AppRoutes.auth;
      if (isLoggedIn && isOnAuth) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.auth,
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingName,
        builder: (context, state) => const OnboardingNameScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingInterests,
        builder: (context, state) => const OnboardingInterestsScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => HomeShellScreen(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const SizedBox.shrink(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.categoryDetail,
        builder: (context, state) => CategoryDetailScreen(
          categoryId: state.pathParameters['categoryId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.topicDetail,
        builder: (context, state) => TopicDetailScreen(
          categoryId: state.pathParameters['categoryId']!,
          topicId: state.pathParameters['topicId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.itemDetail,
        builder: (context, state) => ItemDetailScreen(
          categoryId: state.pathParameters['categoryId']!,
          topicId: state.pathParameters['topicId']!,
          itemId: state.pathParameters['itemId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.customItemForm,
        builder: (context, state) => const CustomItemFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.paywall,
        builder: (context, state) => const PaywallScreen(),
      ),
    ],
  );
});
