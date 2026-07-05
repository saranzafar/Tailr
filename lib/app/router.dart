import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/dashboard/dashboard_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import 'app_settings.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final settings = ref.watch(appSettingsProvider);
  return GoRouter(
    initialLocation: settings.onboarded ? '/' : '/onboarding',
    redirect: (context, state) {
      final onboarding = state.matchedLocation == '/onboarding';
      if (!settings.onboarded && !onboarding) return '/onboarding';
      if (settings.onboarded && onboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
      GoRoute(path: '/', builder: (c, s) => const DashboardScreen()),
      // feature routes appended in Tasks 9-15
    ],
  );
});
