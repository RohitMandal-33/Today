import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/item_type.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/providers/gamification_provider.dart';
import '../../../core/providers/sync_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/xp_feedback.dart';
import '../../../l10n/app_localizations.dart';
import '../../sync/domain/sync_engine.dart';
import '../domain/classify_input.dart';

/// Quick Capture modal sheet (PRD Ch.21.3).
/// Opens over any tab without changing navigation state.
class CaptureSheet extends ConsumerStatefulWidget {
  const CaptureSheet({super.key});

  @override
  ConsumerState<CaptureSheet> createState() => _CaptureSheetState();
}

class _CaptureSheetState extends ConsumerState<CaptureSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _saving = false;
  ItemType _inferredType = ItemType.note;
  bool _userOverrodeType = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _onTextChanged() {
    if (_userOverrodeType) return;
    final next = classifyInput(_controller.text);
    if (next != _inferredType) {
      setState(() => _inferredType = next);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _saving) return;

    setState(() => _saving = true);

    final db = ref.read(databaseProvider);
    final now = DateTime.now();
    final id = const Uuid().v4();

    await db.insertItem(
      ItemsCompanion.insert(
        id: id,
        content: text,
        type: Value(_inferredType.storageValue),
        createdAt: now,
        updatedAt: now,
      ),
    );

    await logEntityChange(
      db,
      entityType: 'item',
      entityId: id,
      operation: 'create',
      payload: {
        'content': text,
        'type': _inferredType.storageValue,
        'created_at': now.toIso8601String(),
      },
    );

    final result = await ref.read(gamificationServiceProvider).onItemCaptured(id);
    if (mounted && result != null) showXpFeedback(context, result);

    // Soft cloud sync — never blocks capture.
    unawaited(ref.read(syncEngineProvider).syncNow());

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            autofocus: true,
            maxLines: 4,
            minLines: 2,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: l10n.captureHint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _userOverrodeType ? 'Saved as' : 'Detected as',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            children: ItemType.values.map((type) {
              final selected = type == _inferredType;
              return FilterChip(
                avatar: Icon(type.icon, size: 18),
                label: Text(type.label),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    _inferredType = type;
                    _userOverrodeType = true;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.captureSave),
          ),
        ],
      ),
    );
  }
}
