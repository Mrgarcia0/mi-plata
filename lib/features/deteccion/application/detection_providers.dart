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
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';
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

/// Los movimientos que están esperando a que se les asigne una cuenta.
class PendingMovementsController extends Notifier<List<ParsedMovement>> {
  @override
  List<ParsedMovement> build() =>
      ref.watch(pendingMovementsStoreProvider).read();
}

/// Los movimientos que esperan cuenta (los de apps sin cuenta asignada).
final pendingMovementsProvider =
    NotifierProvider<PendingMovementsController, List<ParsedMovement>>(
      PendingMovementsController.new,
    );

/// Cuántos movimientos esperan cuenta, por app (su `sourceApp`).
final waitingByAppProvider = Provider<Map<String, int>>((ref) {
  final waiting = ref.watch(pendingMovementsProvider);
  final counts = <String, int>{};
  for (final movement in waiting) {
    counts[movement.sourceApp] = (counts[movement.sourceApp] ?? 0) + 1;
  }
  return counts;
});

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
  ///
  /// Devuelve el resumen de lo que hizo, o `null` si no corrió nada (no hay
  /// sesión o ya había una pasada en curso).
  Future<DetectionSummary?> run() async {
    if (_running || !_ref.read(sessionProvider).isSignedIn) {
      return null;
    }
    _running = true;
    try {
      final summary = await _ref.read(detectionProcessorProvider).run();
      // El procesador pudo dejar movimientos esperando cuenta (o resolverlos),
      // y los detectados quedan pendientes de confirmar: hay que refrescar las
      // listas y los saldos para que lo detectado aparezca en pantalla.
      _ref
        ..invalidate(pendingMovementsProvider)
        ..invalidate(pendingTransactionsProvider)
        ..invalidate(transactionsProvider)
        ..invalidate(accountBalancesProvider);
      return summary;
    } on Object {
      // Un fallo (por ejemplo de red) no puede tumbar la app: se reintenta en
      // la próxima pasada.
      return null;
    } finally {
      _running = false;
    }
  }
}

/// Cuántos movimientos nuevos detectó la última pasada, para poder avisar.
///
/// El ciclo de vida lo escribe al volver al primer plano y la pantalla que
/// muestra el aviso lo limpia después de mostrarlo.
class NewDetectionsController extends Notifier<int> {
  @override
  int build() => 0;

  /// Deja listo el aviso con lo que se acaba de detectar.
  void report(int created) {
    if (created <= 0) {
      return;
    }
    state = created;
  }

  /// Marca el aviso como visto.
  void clear() => state = 0;
}

/// Cuántos movimientos nuevos hay por avisar (0 si no hay nada que avisar).
final newDetectionsCountProvider =
    NotifierProvider<NewDetectionsController, int>(NewDetectionsController.new);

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
