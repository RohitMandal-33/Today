import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/providers/gamification_provider.dart';
import '../../../core/providers/sync_provider.dart';
import '../../../core/widgets/xp_feedback.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../sync/domain/sync_engine.dart';
import '../domain/reflection_prompts.dart';

/// Evening reflection sheet — optional, skippable, no guilt (PRD Ch.21.13).
class ReflectionSheet extends ConsumerStatefulWidget {
  const ReflectionSheet({super.key, this.existing});

  final ReflectionEntry? existing;

  @override
  ConsumerState<ReflectionSheet> createState() => _ReflectionSheetState();
}

class _ReflectionSheetState extends ConsumerState<ReflectionSheet> {
  late final TextEditingController _controller;
  late final String _prompt;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _prompt = widget.existing?.prompt ?? reflectionPromptForDate(DateTime.now());
    _controller = TextEditingController(text: widget.existing?.answer ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final answer = _controller.text.trim();
    if (answer.isEmpty || _saving) return;

    setState(() => _saving = true);

    final db = ref.read(databaseProvider);
    final gamification = ref.read(gamificationServiceProvider);
    final now = DateTime.now();
    final dayStart = DateTime(now.year, now.month, now.day);
    final id = widget.existing?.id ?? const Uuid().v4();

    if (widget.existing == null) {
      await db.insertReflection(
        ReflectionEntriesCompanion.insert(
          id: id,
          date: dayStart,
          prompt: _prompt,
          answer: answer,
          createdAt: now,
        ),
      );
      await logEntityChange(
        db,
        entityType: 'reflection',
        entityId: id,
        operation: 'create',
        payload: {
          'prompt': _prompt,
          'answer': answer,
          'date': dayStart.toIso8601String(),
        },
      );
      final result = await gamification.onReflectionSaved(id);
      if (mounted && result != null) showXpFeedback(context, result);
      unawaited(ref.read(syncEngineProvider).syncNow());
    }

    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isReadOnly = widget.existing != null;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
        top: AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.reflectionTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(_prompt, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            readOnly: isReadOnly,
            autofocus: !isReadOnly,
            maxLines: 4,
            minLines: 2,
            decoration: InputDecoration(
              hintText: l10n.reflectionHint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          if (!isReadOnly) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.reflectionSave),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.reflectionSkip),
            ),
          ],
        ],
      ),
    );
  }
}

void showReflectionSheet(BuildContext context, {ReflectionEntry? existing}) {
  showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => ReflectionSheet(existing: existing),
  );
}
