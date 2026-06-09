import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/role_selection_screen.dart';
import '../../features/auth/screens/verification_screen.dart';
import '../../features/drawing/screens/lab_dashboard_screen.dart';
import '../../features/provider/screens/provider_main_screen.dart';
import '../../features/admin/screens/admin_main_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final box = Hive.box('app_settings');
    final hasSeenOnboarding = box.get('has_seen_onboarding', defaultValue: false);
    final selectedRole = box.get('selected_role');
    
    final isOnboardingPath = state.matchedLocation == '/onboarding';
    final isRoleSelectionPath = state.matchedLocation == '/role-selection';
    final isLoginPath = state.matchedLocation == '/login' || state.matchedLocation == '/';

    // 1. Onboarding check
    if (!hasSeenOnboarding) {
      return isOnboardingPath ? null : '/onboarding';
    }

    // 2. Role selection check
    if (selectedRole == null) {
      return isRoleSelectionPath ? null : '/role-selection';
    }

    // 3. Prevent going back to onboarding/role-selection if already done
    if (isOnboardingPath || isRoleSelectionPath) {
      return '/login';
    }

    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/role-selection',
      builder: (context, state) => const RoleSelectionScreen(),
    ),
    GoRoute(
      path: '/verification',
      builder: (context, state) => const VerificationScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/researcher',
      builder: (context, state) => const LabDashboardScreen(),
    ),
    GoRoute(
      path: '/provider',
      builder: (context, state) => const ProviderMainScreen(),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminMainScreen(),
    ),
  ],
);
