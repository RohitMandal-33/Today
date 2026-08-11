import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/app_localizations.dart';
import '../../gamification/domain/level_curve.dart';

final companionStateProvider = StreamProvider.autoDispose<CompanionState?>((ref) {
  return ref.watch(databaseProvider).watchCompanionState();
});

class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final companionAsync = ref.watch(companionStateProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabJourney)),
      body: companionAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load progress: $e')),
        data: (state) {
          if (state == null) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: EmptyStateCard(message: l10n.journeyEmpty),
            );
          }

          final progress = LevelCurve.xpProgressInLevel(state.xp);
          final needed = LevelCurve.xpNeededForNextLevel(state.xp);
          final progressValue = needed == 0 ? 1.0 : progress / needed;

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
                        backgroundColor:
                            Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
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
                            Text(
                              '${l10n.levelLabel} ${state.level}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${state.xp} ${l10n.xpLabel}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              'Companion mood: ${state.mood}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Progress to next level', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      LinearProgressIndicator(value: progressValue.clamp(0.0, 1.0)),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '$progress / $needed XP',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              EmptyStateCard(
                message: state.xp == 0
                    ? 'Your journey starts here. Capture, complete tasks, and reflect to earn XP.'
                    : l10n.journeyEmpty,
              ),
            ],
          );
        },
      ),
    );
  }
}
