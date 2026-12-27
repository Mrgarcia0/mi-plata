import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';

/// Un pendiente tal como se muestra en la lista: un movimiento suelto o una
/// transferencia entre cuentas propias.
///
/// Una transferencia son dos movimientos (el gasto en una cuenta y el ingreso
/// en la otra) que van juntos: se confirman o se descartan a la vez.
class PendingItem {
  /// Crea el pendiente a partir de sus movimientos (uno o dos).
  const new(this.transactions);

  /// Los movimientos que forman el pendiente.
  final List<Transaction> transactions;

  /// Si es una transferencia entre cuentas propias (dos patas).
  bool get isTransfer => transactions.length > 1;

  /// El movimiento principal: el gasto, si es una transferencia.
  Transaction get movement {
    if (!isTransfer) {
      return transactions.first;
    }
    return transactions.firstWhere(
      (transaction) => transaction.direction == MovementDirection.gasto,
      orElse: () => transactions.first,
    );
  }

  /// El `transfer_group_id` que une las dos patas, si es transferencia.
  String? get transferGroupId => movement.transferGroupId;

  /// Cuándo ocurrió (el del movimiento más reciente del pendiente).
  DateTime get occurredAt => transactions.first.occurredAt;
}

/// Agrupa [transactions] por transferencia y las ordena de la más nueva a la
/// más vieja.
///
/// Las dos patas de una misma transferencia quedan juntas en un solo
/// [PendingItem], en la posición que le toca según su movimiento más reciente.
List<PendingItem> groupPending(List<Transaction> transactions) {
  final sorted = [...transactions]
    ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

  final byGroup = <String, List<Transaction>>{};
  for (final transaction in sorted) {
    final groupId = transaction.transferGroupId;
    if (groupId != null) {
      (byGroup[groupId] ??= <Transaction>[]).add(transaction);
    }
  }

  final items = <PendingItem>[];
  final added = <String>{};
  for (final transaction in sorted) {
    final groupId = transaction.transferGroupId;
    if (groupId == null) {
      items.add(PendingItem([transaction]));
    } else if (added.add(groupId)) {
      items.add(PendingItem(byGroup[groupId]!));
    }
  }
  return items;
}
