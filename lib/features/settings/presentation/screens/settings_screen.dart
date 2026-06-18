// lib/features/settings/presentation/screens/settings_screen.dart

import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.settings_outlined, size: 48, color: colorScheme.outlineVariant),
            const SizedBox(height: 12),
            Text(
              'Settings — coming in Phase 9',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.outlineVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}