import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/atajos/application/shortcuts_repository.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/movimientos/application/transactions_repository.dart';

/// Usa un atajo: si tiene monto, anota el movimiento de una sola vez.
///
/// Devuelve el id de la transacción creada (para poder deshacer con el borrado
/// suave que ya existe), o `null` cuando el atajo tiene monto variable: en ese
/// caso no crea nada, porque la app pedirá escribirlo.
class UseShortcut {
  const new({required this.transactions, required this.shortcuts});

  /// Movimientos: aquí se crea la transacción del atajo.
  final TransactionsRepository transactions;

  /// Atajos: aquí se registra que se usó.
  final ShortcutsRepository shortcuts;

  Future<String?> call(Shortcut shortcut) async {
    final amount = shortcut.amount;
    // Un atajo de monto variable no crea nada por sí solo.
    if (amount == null) {
      return null;
    }
    final accountId = shortcut.accountId ?? await _lastUsedAccountId();
    if (accountId == null) {
      throw const DataException('Primero crea una cuenta para anotar.');
    }
    final transaction = await transactions.createTransaction(
      accountId: accountId,
      amount: amount,
      direction: shortcut.direction,
      occurredAt: DateTime.now(),
      categoryId: shortcut.categoryId,
    );
    await shortcuts.registerUse(shortcut.id);
    return transaction.id;
  }

  /// La cuenta del último movimiento, por si el atajo perdió la suya.
  Future<String?> _lastUsedAccountId() async {
    final recent = await transactions.fetchTransactions(limit: 1);
    return recent.isEmpty ? null : recent.first.accountId;
  }
}
