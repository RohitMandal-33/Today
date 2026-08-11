import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/app_localizations.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(_formatDate(today))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _MorningBriefCard(
            briefFuture: db.getBriefForDate(today),
            onExpand: () => context.push(AppRoutes.todayBrief),
          ),
          const SizedBox(height: AppSpacing.md),
          _MissionCard(briefFuture: db.getBriefForDate(today)),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.tabTimeline, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          StreamBuilder<List<Item>>(
            stream: db.watchAllItems(),
            builder: (context, snapshot) {
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return EmptyStateCard(message: l10n.timelineEmpty);
              }
              return Column(
                children: items.take(5).map((item) => _ItemTile(item: item)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat.yMMMMEEEEd().format(date);
  }
}

class _MorningBriefCard extends StatelessWidget {
  const _MorningBriefCard({required this.briefFuture, required this.onExpand});

  final Future<Brief?> briefFuture;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: InkWell(
        onTap: onExpand,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.morningBriefTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              FutureBuilder<Brief?>(
                future: briefFuture,
                builder: (context, snapshot) {
                  final narrative = snapshot.data?.narrative ?? l10n.morningBriefEmpty;
                  return Text(narrative, style: Theme.of(context).textTheme.bodyLarge);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.briefFuture});

  final Future<Brief?> briefFuture;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.todaysMissionTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            FutureBuilder<Brief?>(
              future: briefFuture,
              builder: (context, snapshot) {
                final mission = snapshot.data?.missionText ??
                    'Capture one thing that matters today — your brief will personalize from there.';
                return Text(mission, style: Theme.of(context).textTheme.bodyLarge);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(_iconForType(item.type)),
      title: Text(item.content),
      subtitle: Text(DateFormat.jm().format(item.createdAt)),
    );
  }

  IconData _iconForType(String type) {
    return switch (type) {
      'task' => Icons.check_circle_outline,
      'event' => Icons.event_outlined,
      'reminder' => Icons.notifications_outlined,
      _ => Icons.note_outlined,
    };
  }
}
