import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mi_plata/app/app.dart';
import 'package:mi_plata/app/theme/theme_preferences.dart';
import 'package:mi_plata/app/theme/theme_providers.dart';
import 'package:mi_plata/core/config/supabase_bootstrap.dart';
import 'package:mi_plata/features/deteccion/application/detection_lifecycle.dart';
import 'package:mi_plata/features/deteccion/application/detection_providers.dart';
import 'package:mi_plata/features/deteccion/application/pending_movements_store.dart';
import 'package:mi_plata/features/deteccion/application/processed_notifications_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // El tema se carga antes de arrancar para que no parpadee al abrir.
  final preferences = await SharedPreferences.getInstance();
  await bootstrapSupabase();
  runApp(
    ProviderScope(
      overrides: [
        themePreferencesStorageProvider.overrideWithValue(
          SharedPreferencesThemeStorage(preferences),
        ),
        processedNotificationsStoreProvider.overrideWithValue(
          ProcessedNotificationsStore(preferences),
        ),
        pendingMovementsStoreProvider.overrideWithValue(
          PendingMovementsStore(preferences),
        ),
      ],
      child: const DetectionLifecycle(child: MiPlataApp()),
    ),
  );
}
