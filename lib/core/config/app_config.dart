import 'package:flutter/foundation.dart';

/// Runtime config. Pass via `--dart-define` when running/building.
///
/// ```bash
/// flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=eyJ...
/// ```
abstract final class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static void logConfig() {
    if (kDebugMode) {
      debugPrint(
        isSupabaseConfigured
            ? 'Supabase configured — cloud sync enabled'
            : 'Supabase not configured — changes queue locally until enabled',
      );
    }
  }
}
