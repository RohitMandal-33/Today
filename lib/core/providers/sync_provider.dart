import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/sync/domain/sync_engine.dart';
import 'database_provider.dart';

final syncEngineProvider = Provider<SyncEngine>((ref) {
  return SyncEngine(ref.watch(databaseProvider));
});

final pendingSyncCountProvider = StreamProvider.autoDispose<int>((ref) {
  return ref.watch(databaseProvider).watchPendingChangeCount();
});

final cloudSyncEnabledProvider = FutureProvider.autoDispose<bool>((ref) {
  return ref.watch(syncEngineProvider).isEnabled();
});

final lastSyncedAtProvider = FutureProvider.autoDispose<DateTime?>((ref) {
  return ref.watch(syncEngineProvider).lastSyncedAt();
});
