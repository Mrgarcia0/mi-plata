import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/utils/uuid.dart';
import 'package:mi_plata/features/cuentas/application/accounts_repository.dart';
import 'package:mi_plata/features/cuentas/domain/account_matching.dart';
import 'package:mi_plata/features/deteccion/application/notification_capture_service.dart';
import 'package:mi_plata/features/deteccion/application/pending_movements_store.dart';
import 'package:mi_plata/features/deteccion/application/processed_notifications_store.dart';
import 'package:mi_plata/features/deteccion/application/profiles_repository.dart';
import 'package:mi_plata/features/deteccion/domain/notification_parser.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';
import 'package:mi_plata/features/deteccion/domain/transfer_matcher.dart';
import 'package:mi_plata/features/movimientos/application/transactions_repository.dart';

/// Qué hizo una pasada del procesador.
class DetectionSummary {
  /// Crea el resumen.
  const new({
    required this.created,
    required this.transfers,
    required this.pendingAccount,
    required this.ignored,
  });

  /// Movimientos nuevos que se subieron (una transferencia cuenta dos).
  final int created;

  /// Transferencias entre cuentas propias que se unieron.
  final int transfers;

  /// Movimientos que quedaron esperando a que se les asigne una cuenta.
  final int pendingAccount;

  /// Capturadas nuevas que no se entendieron y se saltaron.
  final int ignored;

  /// Una pasada sin nada que hacer.
  static const empty = DetectionSummary(
    created: 0,
    transfers: 0,
    pendingAccount: 0,
    ignored: 0,
  );
}

/// Lee lo capturado y lo convierte en movimientos pendientes de confirmar.
///
/// Es el corazón de la detección: no muestra nada, solo lee, empareja y sube.
/// Respeta dos reglas fuertes:
///
/// - **Privacidad:** a Supabase solo suben los campos del movimiento. El
///   título y el texto de la notificación nunca salen del teléfono.
/// - **Sin duplicados:** cada notificación se procesa una sola vez (se
///   recuerdan los ids ya procesados) y el alta es un `upsert` que ignora lo
///   que ya exista.
class DetectionProcessor {
  /// Crea el procesador con sus dependencias.
  new({
    required this._captureService,
    required this._processedStore,
    required this._pendingStore,
    required this._accountsRepository,
    required this._transactionsRepository,
    required this._profilesRepository,
    this._parser = const NotificationParser(),
    this._matcher = const TransferMatcher(),
    this._newGroupId = newUuidV4,
  });

  final NotificationCaptureService _captureService;
  final ProcessedNotificationsStore _processedStore;
  final PendingMovementsStore _pendingStore;
  final AccountsRepository _accountsRepository;
  final TransactionsRepository _transactionsRepository;
  final ProfilesRepository _profilesRepository;
  final NotificationParser _parser;
  final TransferMatcher _matcher;
  final String Function() _newGroupId;

  /// Hace una pasada completa y devuelve el resumen de lo que hizo.
  Future<DetectionSummary> run() async {
    final captured = await _captureService.getCaptured();
    final processed = _processedStore.read();
    final fresh = captured
        .where((notification) => !processed.contains(notification.id))
        .toList();

    final parsed = <ParsedMovement>[];
    var ignored = 0;
    for (final notification in fresh) {
      final movement = _parser.parse(notification);
      if (movement == null) {
        // No se entendió: se marca como procesada y se ignora.
        ignored++;
        continue;
      }
      parsed.add(movement);
    }

    // Se reintentan los que en pasadas anteriores quedaron sin cuenta.
    final waiting = _pendingStore.read();
    final all = [...parsed, ...waiting];

    final userName = await _displayName();
    final match = _matcher.match(all, userName: userName);
    final accounts = await _accountsRepository.fetchAccounts();

    var created = 0;
    var transfers = 0;
    final stillWaiting = <ParsedMovement>[];

    for (final transfer in match.transfers) {
      final fromAccount = accountForMovement(accounts, transfer.desde);
      final toAccount = accountForMovement(accounts, transfer.hacia);
      if (fromAccount == null || toAccount == null) {
        // Sin las dos cuentas no se sube media transferencia: se espera.
        stillWaiting
          ..add(transfer.desde)
          ..add(transfer.hacia);
        continue;
      }
      final groupId = _newGroupId();
      await _upload(
        accountId: fromAccount.id,
        movement: transfer.desde,
        direction: MovementDirection.gasto,
        transferGroupId: groupId,
      );
      await _upload(
        accountId: toAccount.id,
        movement: transfer.hacia,
        direction: MovementDirection.ingreso,
        transferGroupId: groupId,
      );
      transfers++;
      created += 2;
    }

    for (final movement in match.remaining) {
      final account = accountForMovement(accounts, movement);
      if (account == null) {
        // Sin cuenta asignada no se sube: se queda esperando.
        stillWaiting.add(movement);
        continue;
      }
      await _upload(
        accountId: account.id,
        movement: movement,
        direction: movement.direction,
      );
      created++;
    }

    await _pendingStore.write(stillWaiting);
    await _processedStore.addAll(fresh.map((notification) => notification.id));

    return DetectionSummary(
      created: created,
      transfers: transfers,
      pendingAccount: stillWaiting.length,
      ignored: ignored,
    );
  }

  Future<void> _upload({
    required String accountId,
    required ParsedMovement movement,
    required MovementDirection direction,
    String? transferGroupId,
  }) {
    return _transactionsRepository.upsertDetectedTransaction(
      accountId: accountId,
      amount: movement.amount,
      direction: direction,
      occurredAt: movement.postedAt,
      externalRef: movement.notificationId,
      merchant: movement.merchant,
      cardLast4: movement.last4,
      transferGroupId: transferGroupId,
    );
  }

  Future<String?> _displayName() async {
    try {
      final name = await _profilesRepository.fetchDisplayName();
      return (name == null || name.trim().isEmpty) ? null : name;
    } on Object {
      // Sin nombre no se comparan contrapartes; el resto funciona igual.
      return null;
    }
  }
}
