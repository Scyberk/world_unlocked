// lib/features/achievement/presentation/screens/achievement_screen.dart

import 'package:flutter/material.dart';

class AchievementScreen extends StatelessWidget {
  const AchievementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Badges')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events_outlined, size: 48, color: colorScheme.outlineVariant),
            const SizedBox(height: 12),
            Text(
              'Achievements and badges — coming soon',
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