// lib/shared/presentation/widgets/bottom_nav_shell.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';

class BottomNavShell extends StatelessWidget {
  const BottomNavShell({required this.child, super.key});

  final Widget child;

  static const List<_NavItem> _items = [
    _NavItem(
      label: 'Map',
      icon: Icons.map_outlined,
      activeIcon: Icons.map,
      path: RoutePaths.map,
      name: RouteNames.map,
    ),
    _NavItem(
      label: 'Journal',
      icon: Icons.book_outlined,
      activeIcon: Icons.book,
      path: RoutePaths.journal,
      name: RouteNames.journal,
    ),
    _NavItem(
      label: 'Group',
      icon: Icons.group_outlined,
      activeIcon: Icons.group,
      path: RoutePaths.group,
      name: RouteNames.group,
    ),
    _NavItem(
      label: 'Badges',
      icon: Icons.emoji_events_outlined,
      activeIcon: Icons.emoji_events,
      path: RoutePaths.achievement,
      name: RouteNames.achievement,
    ),
    _NavItem(
      label: 'Profile',
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      path: RoutePaths.profile,
      name: RouteNames.profile,
    ),
  ];

  int _activeIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _items.indexWhere((item) => location.startsWith(item.path));
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    final activeIndex = _activeIndex(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: activeIndex,
        onDestinationSelected: (index) {
          if (index == activeIndex) return;
          context.goNamed(_items[index].name);
        },
        indicatorColor: colorScheme.primaryContainer,
        destinations: _items.map((item) {
          return NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.activeIcon),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.path,
    required this.name,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String path;
  final String name;
}