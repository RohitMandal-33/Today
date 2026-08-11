import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/item_type.dart';
import '../../../core/domain/timeline_entry.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/providers/gamification_provider.dart';
import '../../../core/providers/sync_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/xp_feedback.dart';
import '../../../l10n/app_localizations.dart';
import '../../sync/domain/sync_engine.dart';

class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabTimeline)),
      body: StreamBuilder<List<TimelineEntry>>(
        stream: db.watchTimeline(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final entries = snapshot.data ?? [];
          if (entries.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: EmptyStateCard(message: l10n.timelineEmpty),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return switch (entry) {
                ItemTimelineEntry(:final item) => _TimelineItemCard(item: item),
                ReflectionTimelineEntry(:final reflection) =>
                  _ReflectionCard(reflection: reflection),
              };
            },
          );
        },
      ),
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  const _ReflectionCard({required this.reflection});

  final ReflectionEntry reflection;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
      child: ListTile(
        leading: const Icon(Icons.nightlight_round),
        title: Text(reflection.prompt),
        subtitle: Text(reflection.answer),
        isThreeLine: true,
      ),
    );
  }
}

class _TimelineItemCard extends ConsumerWidget {
  const _TimelineItemCard({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = ItemType.fromStorage(item.type);
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        leading: IconButton(
          tooltip: item.isCompleted ? 'Mark incomplete' : 'Mark complete',
          icon: Icon(
            item.isCompleted ? Icons.check_circle : Icons.circle_outlined,
            color: item.isCompleted ? theme.colorScheme.primary : null,
          ),
          onPressed: () async {
            final db = ref.read(databaseProvider);
            final gamification = ref.read(gamificationServiceProvider);
            final markingComplete = !item.isCompleted;
            await db.setItemCompleted(item, completed: markingComplete);
            await logEntityChange(
              db,
              entityType: 'item',
              entityId: item.id,
              operation: 'update',
              payload: {
                'is_completed': markingComplete,
                'updated_at': DateTime.now().toIso8601String(),
              },
            );
            unawaited(ref.read(syncEngineProvider).syncNow());
            if (markingComplete && item.type == ItemType.task.storageValue && context.mounted) {
              final result = await gamification.onTaskCompleted(item.id);
              if (result != null && context.mounted) showXpFeedback(context, result);
            }
          },
        ),
        title: Text(
          item.content,
          style: item.isCompleted
              ? theme.textTheme.titleMedium?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colorScheme.onSurfaceVariant,
                )
              : null,
        ),
        subtitle: Text(
          '${type.label} · ${DateFormat.yMMMd().add_jm().format(item.createdAt)}',
        ),
        trailing: PopupMenuButton<_ItemAction>(
          onSelected: (action) => _handleAction(context, ref, action),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: _ItemAction.edit,
              child: Text('Edit'),
            ),
            const PopupMenuItem(
              value: _ItemAction.reclassify,
              child: Text('Change type'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    _ItemAction action,
  ) async {
    final db = ref.read(databaseProvider);
    switch (action) {
      case _ItemAction.edit:
        final edited = await _promptEdit(context, item.content);
        if (edited == null || edited.trim().isEmpty) return;
        await db.setItemContent(item, edited.trim());
        await logEntityChange(
          db,
          entityType: 'item',
          entityId: item.id,
          operation: 'update',
          payload: {
            'content': edited.trim(),
            'updated_at': DateTime.now().toIso8601String(),
          },
        );
        unawaited(ref.read(syncEngineProvider).syncNow());
      case _ItemAction.reclassify:
        final next = await _promptType(context, ItemType.fromStorage(item.type));
        if (next == null) return;
        await db.setItemType(item, next.storageValue);
        await logEntityChange(
          db,
          entityType: 'item',
          entityId: item.id,
          operation: 'update',
          payload: {
            'type': next.storageValue,
            'updated_at': DateTime.now().toIso8601String(),
          },
        );
        unawaited(ref.read(syncEngineProvider).syncNow());
    }
  }

  Future<String?> _promptEdit(BuildContext context, String current) {
    final controller = TextEditingController(text: current);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit item'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<ItemType?> _promptType(BuildContext context, ItemType current) {
    return showModalBottomSheet<ItemType>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(title: Text('Change type')),
              ...ItemType.values.map(
                (type) => ListTile(
                  leading: Icon(type.icon),
                  title: Text(type.label),
                  trailing: type == current ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, type),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

enum _ItemAction { edit, reclassify }
