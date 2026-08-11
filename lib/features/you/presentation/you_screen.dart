import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/config/app_config.dart';
import '../../../core/providers/calendar_provider.dart';
import '../../../core/providers/sync_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../calendar/domain/calendar_service.dart';
import '../../notifications/presentation/notification_settings_sheet.dart';
import '../../sync/domain/sync_engine.dart';

class YouScreen extends ConsumerStatefulWidget {
  const YouScreen({super.key});

  @override
  ConsumerState<YouScreen> createState() => _YouScreenState();
}

class _YouScreenState extends ConsumerState<YouScreen> {
  bool _syncing = false;

  Future<void> _runSync({required bool enableFirst}) async {
    setState(() => _syncing = true);
    final engine = ref.read(syncEngineProvider);
    final result = enableFirst ? await engine.enableCloudSync() : await engine.syncNow();
    ref.invalidate(cloudSyncEnabledProvider);
    ref.invalidate(lastSyncedAtProvider);
    if (mounted) {
      setState(() => _syncing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_messageFor(result)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _messageFor(SyncResult result) {
    return switch (result.status) {
      SyncStatus.synced => result.pushed == 0
          ? 'Already up to date'
          : 'Synced ${result.pushed} change(s)',
      SyncStatus.queuedOffline => result.message ?? 'Changes queued offline',
      SyncStatus.notConfigured => result.message ?? 'Cloud sync not configured',
      SyncStatus.error => 'Sync failed: ${result.message}',
      SyncStatus.syncing || SyncStatus.idle => 'Sync complete',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final connectedAsync = ref.watch(calendarConnectedProvider);
    final pendingAsync = ref.watch(pendingSyncCountProvider);
    final syncEnabledAsync = ref.watch(cloudSyncEnabledProvider);
    final lastSyncedAsync = ref.watch(lastSyncedAtProvider);

    final pending = pendingAsync.asData?.value ?? 0;
    final syncEnabled = syncEnabledAsync.asData?.value ?? false;
    final lastSynced = lastSyncedAsync.asData?.value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabYou)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(l10n.guestModeBanner, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.syncTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    AppConfig.isSupabaseConfigured
                        ? (syncEnabled
                            ? l10n.syncEnabled
                            : l10n.syncEnableHint)
                        : l10n.syncNotConfigured,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    pending == 0
                        ? l10n.syncNoPending
                        : l10n.syncPendingCount(pending),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (lastSynced != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${l10n.syncLastAt}: ${DateFormat.yMMMd().add_jm().format(lastSynced)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      if (!syncEnabled)
                        FilledButton.tonal(
                          onPressed: _syncing ? null : () => _runSync(enableFirst: true),
                          child: Text(l10n.syncEnable),
                        )
                      else ...[
                        FilledButton.tonal(
                          onPressed: _syncing ? null : () => _runSync(enableFirst: false),
                          child: _syncing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(l10n.syncNow),
                        ),
                        TextButton(
                          onPressed: _syncing
                              ? null
                              : () async {
                                  await ref.read(syncEngineProvider).disableCloudSync();
                                  ref.invalidate(cloudSyncEnabledProvider);
                                },
                          child: Text(l10n.syncDisable),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          connectedAsync.when(
            loading: () => const ListTile(
              leading: Icon(Icons.calendar_month_outlined),
              title: Text('Calendar'),
              trailing: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (_, _) => ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: Text(l10n.calendarTitle),
              subtitle: Text(l10n.calendarConnectHint),
            ),
            data: (connected) => ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: Text(l10n.calendarTitle),
              subtitle: Text(connected ? l10n.calendarConnected : l10n.calendarConnectHint),
              trailing: connected
                  ? TextButton(
                      onPressed: () async {
                        await ref.read(calendarServiceProvider).disconnect();
                        ref.invalidate(calendarConnectedProvider);
                      },
                      child: Text(l10n.calendarDisconnect),
                    )
                  : TextButton(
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
            ),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(l10n.settingsTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: const Text('Appearance'),
            subtitle: const Text('Follow system'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: Text(l10n.notificationsTitle),
            subtitle: Text(l10n.notificationsSubtitle),
            onTap: () => showNotificationSettings(context),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy & Data'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Export Data'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
