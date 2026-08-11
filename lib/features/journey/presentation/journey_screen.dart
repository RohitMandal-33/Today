import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/database_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/app_localizations.dart';

class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabJourney)),
      body: FutureBuilder(
        future: db.getCompanionState(),
        builder: (context, snapshot) {
          final state = snapshot.data;
          if (state == null) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: EmptyStateCard(message: l10n.journeyEmpty),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                        child: Text(
                          '${state.level}',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Level ${state.level}', style: Theme.of(context).textTheme.titleMedium),
                            Text('${state.xp} XP', style: Theme.of(context).textTheme.bodyMedium),
                            Text('Companion mood: ${state.mood}', style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              EmptyStateCard(message: l10n.journeyEmpty),
            ],
          );
        },
      ),
    );
  }
}
