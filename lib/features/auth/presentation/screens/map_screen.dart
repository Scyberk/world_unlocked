// lib/features/map/presentation/screens/map_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/route_names.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.goNamed(RouteNames.settings),
          ),
        ],
      ),
      // Phase 7 replaces this with the flutter_map implementation.
      body: const Center(
        child: _Placeholder(
          icon: Icons.map_outlined,
          label: 'Map view coming in Phase 7',
        ),
      ),
    );
  }
}

// ── Shared placeholder widget (private to this file) ─────────────────────────
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 48, color: colorScheme.outlineVariant),
        const SizedBox(height: 12),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.outlineVariant,
              ),
        ),
      ],
    );
  }
}