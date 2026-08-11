import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/database_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

class MorningBriefScreen extends ConsumerWidget {
  const MorningBriefScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.morningBriefTitle)),
      body: FutureBuilder(
        future: db.getBriefForDate(today),
        builder: (context, snapshot) {
          final brief = snapshot.data;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text(
                DateFormat.yMMMMEEEEd().format(today),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                brief?.narrative ?? l10n.morningBriefEmpty,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              if (brief?.missionText != null) ...[
                const SizedBox(height: AppSpacing.xl),
                Text(l10n.todaysMissionTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(brief!.missionText!, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ],
          );
        },
      ),
    );
  }
}
