// lib/core/router/app_router.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/achievement/presentation/screens/achievement_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/group/presentation/screens/group_screen.dart';
import '../../features/journal/presentation/screens/journal_screen.dart';
import '../../features/map/presentation/screens/map_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/widgets/bottom_nav_shell.dart';
import 'route_names.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  // GoRouter re-evaluates the redirect whenever this notifier fires.
  final authNotifier = ref.watch(authProvider.notifier);
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: false,
    refreshListenable: _AuthNotifierListenable(ref),
    redirect: (BuildContext context, GoRouterState state) {
      final currentPath = state.matchedLocation;
      final status = authState.status;

      // While auth status is unknown, stay on splash.
      if (status == AuthStatus.unknown) {
        return currentPath == RoutePaths.splash ? null : RoutePaths.splash;
      }

      final isOnSplash = currentPath == RoutePaths.splash;
      final isOnLogin = currentPath == RoutePaths.login;

      // Redirect unauthenticated users to login.
      if (status == AuthStatus.unauthenticated) {
        if (isOnLogin || isOnSplash) return null;
        return RoutePaths.login;
      }

      // Redirect authenticated users away from auth screens.
      if (status == AuthStatus.authenticated) {
        if (isOnSplash || isOnLogin) return RoutePaths.map;
      }

      return null;
    },
    routes: [
      // ── Splash ──────────────────────────────────────────────
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // ── Login ───────────────────────────────────────────────
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),

      // ── Settings (pushed over shell) ─────────────────────────
      GoRoute(
        path: RoutePaths.settings,
        name: RouteNames.settings,
        builder: (context, state) => const SettingsScreen(),
      ),

      // ── Shell (bottom nav tabs) ──────────────────────────────
      ShellRoute(
        builder: (context, state, child) => BottomNavShell(child: child),
        routes: [
          GoRoute(
            path: RoutePaths.map,
            name: RouteNames.map,
            builder: (context, state) => const MapScreen(),
          ),
          GoRoute(
            path: RoutePaths.journal,
            name: RouteNames.journal,
            builder: (context, state) => const JournalScreen(),
          ),
          GoRoute(
            path: RoutePaths.group,
            name: RouteNames.group,
            builder: (context, state) => const GroupScreen(),
          ),
          GoRoute(
            path: RoutePaths.achievement,
            name: RouteNames.achievement,
            builder: (context, state) => const AchievementScreen(),
          ),
          GoRoute(
            path: RoutePaths.profile,
            name: RouteNames.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
}

// ── Listenable bridge ────────────────────────────────────────────────────────
// GoRouter's refreshListenable requires a Listenable.
// This bridges Riverpod's auth state changes to GoRouter's refresh mechanism.

class _AuthNotifierListenable extends ChangeNotifier {
  _AuthNotifierListenable(Ref ref) {
    ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }
}