// lib/features/journal/presentation/screens/journal_screen.dart

import 'package:flutter/material.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Journal')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.book_outlined, size: 48, color: colorScheme.outlineVariant),
            const SizedBox(height: 12),
            Text(
              'Exploration journal — coming soon',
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