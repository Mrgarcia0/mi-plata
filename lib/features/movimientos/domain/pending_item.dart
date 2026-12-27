import 'package:mi_plata/features/movimientos/domain/movement_group.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';

/// Un pendiente tal como se muestra en la lista: un movimiento suelto o una
/// transferencia entre cuentas propias.
///
/// Una transferencia son dos movimientos (el gasto en una cuenta y el ingreso
/// en la otra) que van juntos: se confirman o se descartan a la vez.
class PendingItem extends MovementGroup {
  /// Crea el pendiente a partir de sus movimientos (uno o dos).
  const new(super.transactions);
}

/// Agrupa [transactions] por transferencia y las ordena de la más nueva a la
/// más vieja.
///
/// Las dos patas de una misma transferencia quedan juntas en un solo
/// [PendingItem], en la posición que le toca según su movimiento más reciente.
List<PendingItem> groupPending(List<Transaction> transactions) => [
  for (final group in groupByTransfer(transactions))
    PendingItem(group.transactions),
];
