import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mi_plata/core/config/env.dart';

/// Si Supabase quedó configurado (es decir, si llegaron las variables con
/// `--dart-define`). Se expone como provider para poder simularlo en pruebas.
final supabaseConfiguredProvider = Provider<bool>((ref) => Env.hasSupabase);
