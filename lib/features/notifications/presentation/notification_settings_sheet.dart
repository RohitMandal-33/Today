import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/notification_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/notification_preferences.dart';

class NotificationSettingsSheet extends ConsumerStatefulWidget {
  const NotificationSettingsSheet({super.key});

  @override
  ConsumerState<NotificationSettingsSheet> createState() =>
      _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState extends ConsumerState<NotificationSettingsSheet> {
  NotificationPreferences? _prefs;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    NotificationPreferences.load().then((value) {
      if (mounted) setState(() => _prefs = value);
    });
  }

  Future<void> _save(NotificationPreferences next) async {
    setState(() {
      _prefs = next;
      _saving = true;
    });
    await ref.read(notificationEngineProvider).updatePreferences(next);
    ref.invalidate(notificationPreferencesProvider);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prefs = _prefs;

    if (prefs == null) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.notificationsTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.notificationsSubtitle, style: Theme.of(context).textTheme.bodyMedium),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.notificationsEnabled),
              value: prefs.enabled,
              onChanged: _saving
                  ? null
                  : (value) => _save(prefs.copyWith(enabled: value)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.notificationsMorning),
              subtitle: Text(
                '${prefs.morningHour.toString().padLeft(2, '0')}:${prefs.morningMinute.toString().padLeft(2, '0')}',
              ),
              value: prefs.morningBrief,
              onChanged: !prefs.enabled || _saving
                  ? null
                  : (value) => _save(prefs.copyWith(morningBrief: value)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.notificationsMission),
              subtitle: Text(
                '${prefs.missionHour.toString().padLeft(2, '0')}:${prefs.missionMinute.toString().padLeft(2, '0')}',
              ),
              value: prefs.missionNudge,
              onChanged: !prefs.enabled || _saving
                  ? null
                  : (value) => _save(prefs.copyWith(missionNudge: value)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.notificationsReflection),
              subtitle: Text(
                '${prefs.reflectionHour.toString().padLeft(2, '0')}:${prefs.reflectionMinute.toString().padLeft(2, '0')}',
              ),
              value: prefs.eveningReflection,
              onChanged: !prefs.enabled || _saving
                  ? null
                  : (value) => _save(prefs.copyWith(eveningReflection: value)),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.notificationsQuietHours(
                '${prefs.quietStartHour.toString().padLeft(2, '0')}:00',
                '${prefs.quietEndHour.toString().padLeft(2, '0')}:00',
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      final granted =
                          await ref.read(notificationEngineProvider).requestPermissionAndReschedule();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            granted
                                ? l10n.notificationsPermissionGranted
                                : l10n.notificationsPermissionDenied,
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
              child: Text(l10n.notificationsAllow),
            ),
          ],
        ),
      ),
    );
  }
}

void showNotificationSettings(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const NotificationSettingsSheet(),
  );
}
