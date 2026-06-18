// lib/core/router/route_names.dart

abstract final class RouteNames {
  // Root
  static const String splash = 'splash';
  static const String login = 'login';

  // Shell (bottom nav tabs)
  static const String map = 'map';
  static const String journal = 'journal';
  static const String group = 'group';
  static const String achievement = 'achievement';
  static const String profile = 'profile';

  // Settings (pushed over shell)
  static const String settings = 'settings';
}

abstract final class RoutePaths {
  static const String splash = '/splash';
  static const String login = '/login';

  // Shell root
  static const String map = '/map';
  static const String journal = '/journal';
  static const String group = '/group';
  static const String achievement = '/achievement';
  static const String profile = '/profile';

  // Pushed independently
  static const String settings = '/settings';
}