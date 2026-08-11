import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/app_config.dart';
import '../../../core/database/app_database.dart';

enum SyncStatus { idle, syncing, synced, queuedOffline, error, notConfigured }

class SyncResult {
  const SyncResult({
    required this.status,
    this.pushed = 0,
    this.message,
  });

  final SyncStatus status;
  final int pushed;
  final String? message;
}

/// Offline-first change-log sync (PRD Ch.21.20).
///
/// Local Drift is always source of truth. Pending `sync_changes` are pushed
/// when Supabase is configured and the user has enabled sync (anonymous auth).
class SyncEngine {
  SyncEngine(this._db);

  final AppDatabase _db;

  static const _prefsEnabledKey = 'cloud_sync_enabled';
  static const _prefsLastSyncKey = 'cloud_sync_last_at';
  static const _prefsGuestIdKey = 'guest_user_id';

  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefsEnabledKey) ?? false;
  }

  Future<DateTime?> lastSyncedAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsLastSyncKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<String> guestUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_prefsGuestIdKey);
    if (existing != null) return existing;
    final id = const Uuid().v4();
    await prefs.setString(_prefsGuestIdKey, id);
    return id;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsEnabledKey, enabled);
  }

  Future<SyncResult> enableCloudSync() async {
    if (!AppConfig.isSupabaseConfigured) {
      return const SyncResult(
        status: SyncStatus.notConfigured,
        message: 'Add SUPABASE_URL and SUPABASE_ANON_KEY to enable cloud sync.',
      );
    }

    await _ensureSupabase();
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) {
      await client.auth.signInAnonymously();
    }
    await setEnabled(true);
    return syncNow();
  }

  Future<void> disableCloudSync() async {
    await setEnabled(false);
    if (AppConfig.isSupabaseConfigured) {
      try {
        await _ensureSupabase();
        await Supabase.instance.client.auth.signOut();
      } catch (_) {}
    }
  }

  Future<SyncResult> syncNow() async {
    final pending = await _db.getPendingChanges();
    if (!AppConfig.isSupabaseConfigured) {
      return SyncResult(
        status: SyncStatus.queuedOffline,
        pushed: 0,
        message: '${pending.length} change(s) waiting — cloud not configured yet.',
      );
    }

    final enabled = await isEnabled();
    if (!enabled) {
      return SyncResult(
        status: SyncStatus.queuedOffline,
        pushed: 0,
        message: '${pending.length} change(s) waiting — enable sync in You.',
      );
    }

    try {
      await _ensureSupabase();
      final client = Supabase.instance.client;
      if (client.auth.currentUser == null) {
        await client.auth.signInAnonymously();
      }
      final userId = client.auth.currentUser!.id;

      if (pending.isEmpty) {
        await _setLastSynced(DateTime.now());
        return const SyncResult(status: SyncStatus.synced, pushed: 0);
      }

      final rows = pending
          .map(
            (change) => {
              'id': '${userId}_${change.id}',
              'user_id': userId,
              'entity_type': change.entityType,
              'entity_id': change.entityId,
              'operation': change.operation,
              'payload': _decodePayload(change.payload),
              'created_at': change.createdAt.toUtc().toIso8601String(),
            },
          )
          .toList();

      await client.from('sync_changes').upsert(rows);
      await _db.markChangesSynced(pending.map((c) => c.id));
      await _setLastSynced(DateTime.now());

      return SyncResult(status: SyncStatus.synced, pushed: pending.length);
    } catch (e) {
      return SyncResult(
        status: SyncStatus.error,
        pushed: 0,
        message: e.toString(),
      );
    }
  }

  Future<void> _setLastSynced(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsLastSyncKey, time.toIso8601String());
  }

  Object? _decodePayload(String payload) {
    try {
      return jsonDecode(payload);
    } catch (_) {
      return payload;
    }
  }

  static var _supabaseReady = false;

  Future<void> _ensureSupabase() async {
    if (_supabaseReady || !AppConfig.isSupabaseConfigured) return;
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
    _supabaseReady = true;
  }
}

Future<void> logEntityChange(
  AppDatabase db, {
  required String entityType,
  required String entityId,
  required String operation,
  required Map<String, Object?> payload,
}) {
  return db.logChange(
    SyncChangesCompanion.insert(
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      payload: jsonEncode(payload),
      createdAt: DateTime.now(),
    ),
  );
}
