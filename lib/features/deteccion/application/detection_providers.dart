import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/features/auth/application/auth_providers.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/deteccion/application/deteccion_providers.dart';
import 'package:mi_plata/features/deteccion/application/detection_processor.dart';
import 'package:mi_plata/features/deteccion/application/pending_movements_store.dart';
import 'package:mi_plata/features/deteccion/application/processed_notifications_store.dart';
import 'package:mi_plata/features/deteccion/application/profiles_repository.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Dónde se recuerdan los ids de las notificaciones ya procesadas.
///
/// Se inyecta en `main()` con la implementación de `shared_preferences`.
final processedNotificationsStoreProvider =
    Provider<ProcessedNotificationsStore>(
      (ref) => throw UnimplementedError(
        'Falta inyectar el almacén de ids procesados.',
      ),
    );

/// Dónde se guardan los movimientos que esperan a que se les asigne cuenta.
///
/// Se inyecta en `main()` con la implementación de `shared_preferences`.
final pendingMovementsStoreProvider = Provider<PendingMovementsStore>(
  (ref) => throw UnimplementedError(
    'Falta inyectar el almacén de movimientos pendientes.',
  ),
);

/// De dónde se lee el perfil del usuario. En las pruebas se sobreescribe.
final profilesRepositoryProvider = Provider<ProfilesRepository>(
  (ref) => SupabaseProfilesRepository(
    SupabaseClientGateway(Supabase.instance.client),
  ),
);

/// El procesador de detección, con sus dependencias ya armadas.
final detectionProcessorProvider = Provider<DetectionProcessor>(
  (ref) => DetectionProcessor(
    captureService: ref.watch(notificationCaptureServiceProvider),
    processedStore: ref.watch(processedNotificationsStoreProvider),
    pendingStore: ref.watch(pendingMovementsStoreProvider),
    accountsRepository: ref.watch(accountsRepositoryProvider),
    transactionsRepository: ref.watch(transactionsRepositoryProvider),
    profilesRepository: ref.watch(profilesRepositoryProvider),
  ),
);

/// Corre la detección cuando hace falta, sin dejar que dos pasadas se pisen.
class DetectionRunner {
  /// Crea el runner sobre el contenedor de Riverpod.
  new(this._ref);

  final Ref _ref;

  bool _running = false;

  /// Hace una pasada si hay sesión y no hay otra en curso.
  Future<void> run() async {
    if (_running || !_ref.read(sessionProvider).isSignedIn) {
      return;
    }
    _running = true;
    try {
      await _ref.read(detectionProcessorProvider).run();
    } on Object {
      // Un fallo (por ejemplo de red) no puede tumbar la app: se reintenta en
      // la próxima pasada.
    } finally {
      _running = false;
    }
  }
}

/// El runner de detección. Al crearse, dispara una pasada al iniciar sesión.
final detectionRunnerProvider = Provider<DetectionRunner>((ref) {
  final runner = DetectionRunner(ref);
  ref.listen(sessionProvider, (_, next) {
    if (next.isSignedIn) {
      unawaited(runner.run());
    }
  }, fireImmediately: true);
  return runner;
});
