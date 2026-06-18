// lib/features/group/presentation/screens/group_screen.dart

import 'package:flutter/material.dart';

class GroupScreen extends StatelessWidget {
  const GroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Group')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.group_outlined, size: 48, color: colorScheme.outlineVariant),
            const SizedBox(height: 12),
            Text(
              'Groups and shared exploration — coming soon',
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