import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import 'today_brief_provider.dart';

class MorningBriefScreen extends ConsumerWidget {
  const MorningBriefScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final today = DateTime.now();
    final briefAsync = ref.watch(todayBriefProvider);
    final brief = briefAsync.asData?.value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.morningBriefTitle)),
      body: brief == null
          ? (briefAsync.hasError
              ? Center(child: Text('Could not load brief: ${briefAsync.error}'))
              : const Center(child: CircularProgressIndicator()))
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text(
                  DateFormat.yMMMMEEEEd().format(today),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(brief.narrative, style: Theme.of(context).textTheme.bodyLarge),
                if (brief.missionText != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Text(l10n.todaysMissionTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(brief.missionText!, style: Theme.of(context).textTheme.bodyLarge),
                ],
              ],
            ),
    );
  }
}
