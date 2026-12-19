import 'package:flutter/foundation.dart';
import 'package:mi_plata/core/config/env.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Initializes Supabase when the environment variables are defined.
///
/// If they are missing, the app boots anyway and only prints a debug warning
/// reminding to pass `--dart-define`.
Future<void> bootstrapSupabase() async {
  if (!Env.hasSupabase) {
    if (kDebugMode) {
      debugPrint(
        'Supabase is not configured: pass SUPABASE_URL and '
        'SUPABASE_ANON_KEY with --dart-define to enable it.',
      );
    }
    return;
  }

  // `publishableKey` es el nombre vigente de la llave anónima en
  // `supabase_flutter` (`anonKey` está deprecado).
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
  );
}
