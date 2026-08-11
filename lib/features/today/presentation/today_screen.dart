import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/item_type.dart';
import '../../../core/providers/calendar_provider.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/app_localizations.dart';
import '../../calendar/domain/calendar_service.dart';
import '../../calendar/domain/day_calendar_event.dart';
import '../../reflection/presentation/reflection_sheet.dart';
import 'today_brief_provider.dart';

export 'today_brief_provider.dart' show todayBriefProvider;

final itemsStreamProvider = StreamProvider.autoDispose<List<Item>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchAllItems();
});

final todayReflectionProvider = StreamProvider.autoDispose<ReflectionEntry?>((ref) {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now();
  return db.watchAllReflections().map((reflections) {
    for (final reflection in reflections) {
      if (reflection.date.year == now.year &&
          reflection.date.month == now.month &&
          reflection.date.day == now.day) {
        return reflection;
      }
    }
    return null;
  });
});

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final today = DateTime.now();
    final briefAsync = ref.watch(todayBriefProvider);
    final itemsAsync = ref.watch(itemsStreamProvider);
    final reflectionAsync = ref.watch(todayReflectionProvider);
    final calendarAsync = ref.watch(todayCalendarEventsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_formatDate(today)),
        actions: [
          IconButton(
            tooltip: l10n.calendarRefresh,
            icon: const Icon(Icons.sync),
            onPressed: () async {
              await ref.read(calendarServiceProvider).syncWindow();
              ref.invalidate(calendarConnectedProvider);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _MorningBriefCard(
            briefAsync: briefAsync,
            onExpand: () => context.push(AppRoutes.todayBrief),
          ),
          const SizedBox(height: AppSpacing.md),
          _MissionCard(briefAsync: briefAsync),
          const SizedBox(height: AppSpacing.md),
          _CalendarCard(calendarAsync: calendarAsync),
          const SizedBox(height: AppSpacing.md),
          _ReflectionCard(reflectionAsync: reflectionAsync),
          const SizedBox(height: AppSpacing.md),
          Text('Open today', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          itemsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Could not load items: $e'),
            data: (items) {
              final open = items.where((i) => !i.isCompleted).take(5).toList();
              if (open.isEmpty) {
                return EmptyStateCard(message: l10n.timelineEmpty);
              }
              return Column(
                children: open.map((item) => _ItemTile(item: item)).toList(),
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
  const _MorningBriefCard({required this.briefAsync, required this.onExpand});

  final AsyncValue<Brief> briefAsync;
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
              Text(
                _briefNarrative(briefAsync, l10n.morningBriefEmpty),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.briefAsync});

  final AsyncValue<Brief> briefAsync;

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
            Text(
              _briefMission(
                briefAsync,
                'Capture one thing that matters today — your brief will personalize from there.',
              ),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarCard extends ConsumerWidget {
  const _CalendarCard({required this.calendarAsync});

  final AsyncValue<List<DayCalendarEvent>> calendarAsync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final connectedAsync = ref.watch(calendarConnectedProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.calendarTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            connectedAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => Text(l10n.calendarConnectHint),
              data: (connected) {
                if (!connected) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.calendarConnectHint, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton.tonal(
                        onPressed: () async {
                          final result = await ref.read(calendarServiceProvider).connect();
                          ref.invalidate(calendarConnectedProvider);
                          if (!context.mounted) return;
                          final message = switch (result) {
                            CalendarConnectResult.connected => l10n.calendarConnected,
                            CalendarConnectResult.denied => l10n.calendarDenied,
                          };
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
                          );
                        },
                        child: Text(l10n.calendarConnect),
                      ),
                    ],
                  );
                }

                return calendarAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => Text(
                    l10n.calendarEmpty,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  data: (events) {
                    if (events.isEmpty) {
                      return Text(l10n.calendarEmpty, style: Theme.of(context).textTheme.bodyLarge);
                    }
                    return Column(
                      children: events.take(4).map((event) {
                        final time = event.allDay
                            ? l10n.calendarAllDay
                            : DateFormat.jm().format(event.startAt);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.event_outlined),
                          title: Text(event.title),
                          subtitle: Text(
                            event.calendarName == null
                                ? time
                                : '$time · ${event.calendarName}',
                          ),
                        );
                      }).toList(),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  const _ReflectionCard({required this.reflectionAsync});

  final AsyncValue<ReflectionEntry?> reflectionAsync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: reflectionAsync.when(
          loading: () => const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          error: (_, _) => Text(l10n.reflectionPrompt),
          data: (reflection) {
            if (reflection != null) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.nightlight_round, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: AppSpacing.sm),
                      Text(l10n.reflectionTitle, style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.reflectionDone, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    reflection.answer,
                    style: Theme.of(context).textTheme.bodyLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  TextButton(
                    onPressed: () => showReflectionSheet(context, existing: reflection),
                    child: const Text('View'),
                  ),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.reflectionTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.reflectionPrompt, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.md),
                FilledButton.tonal(
                  onPressed: () => showReflectionSheet(context),
                  child: Text(l10n.reflectionStart),
                ),
              ],
            );
          },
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
    final type = ItemType.fromStorage(item.type);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(type.icon),
      title: Text(item.content),
      subtitle: Text('${type.label} · ${DateFormat.jm().format(item.createdAt)}'),
    );
  }
}

/// Prefer previous brief text while a new one regenerates — avoids flicker.
String _briefNarrative(AsyncValue<Brief> briefAsync, String fallback) {
  return briefAsync.when(
    skipLoadingOnReload: true,
    skipLoadingOnRefresh: true,
    data: (brief) => brief.narrative,
    loading: () => briefAsync.asData?.value.narrative ?? fallback,
    error: (_, _) => briefAsync.asData?.value.narrative ?? fallback,
  );
}

String _briefMission(AsyncValue<Brief> briefAsync, String fallback) {
  return briefAsync.when(
    skipLoadingOnReload: true,
    skipLoadingOnRefresh: true,
    data: (brief) => brief.missionText ?? fallback,
    loading: () => briefAsync.asData?.value.missionText ?? fallback,
    error: (_, _) => briefAsync.asData?.value.missionText ?? fallback,
  );
}
