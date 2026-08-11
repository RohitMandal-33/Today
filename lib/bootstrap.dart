import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/database_provider.dart';

Future<void> bootstrap(ProviderContainer container) async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = container.read(databaseProvider);
  await db.ensureCompanionState();

  // Supabase, Firebase, and biometric lock initialize here in later sprints.
}
