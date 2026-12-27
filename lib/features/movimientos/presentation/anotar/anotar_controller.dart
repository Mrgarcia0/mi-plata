import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/domain/amount_input.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';

/// Signo menos tipográfico (U+2212) que va delante de un gasto.
const String _minusSign = '\u2212';

/// El monto con su signo según la dirección: "−$18.000" o "+$18.000".
String formatSignedAmount(int amount, MovementDirection direction) {
  return direction == MovementDirection.gasto
      ? '$_minusSign${formatCop(amount)}'
      : '+${formatCop(amount)}';
}

/// Une frases en español: "a", "a y b", "a, b y c".
String _joinPhrases(List<String> parts) {
  if (parts.length == 1) {
    return parts.first;
  }
  final head = parts.sublist(0, parts.length - 1).join(', ');
  return '$head y ${parts.last}';
}

/// El estado del formulario de Anotar, sin widgets ni Riverpod.
///
/// Guarda el monto, la categoría, la cuenta, la fecha y el atajo en curso,
/// y resuelve la validación de qué falta para poder guardar. Se puede probar
/// sola.
class AnotarController {
  /// Arma el estado a partir de un movimiento a editar (o de cero si es nuevo).
  new({Transaction? transaction, DateTime? now})
    : _direction = transaction?.direction ?? MovementDirection.gasto,
      _amount = AmountInput(transaction?.amount.toString() ?? ''),
      categoryId = transaction?.categoryId,
      _accountId = transaction?.accountId,
      _date = transaction?.occurredAt.toLocal() ?? now ?? DateTime.now();

  MovementDirection _direction;
  AmountInput _amount;
  String? _accountId;
  DateTime _date;
  String? _selectedShortcutId;

  /// Gasto o ingreso.
  MovementDirection get direction => _direction;

  /// El monto escrito, en pesos.
  int get amount => _amount.value;

  /// La categoría elegida, si hay.
  String? categoryId;

  /// La cuenta elegida, si hay.
  String? get accountId => _accountId;

  /// El día del movimiento.
  DateTime get date => _date;

  /// El atajo de monto variable que se está anotando, si hay.
  String? get selectedShortcutId => _selectedShortcutId;

  /// Si se guarda también como atajo.
  bool saveAsShortcut = false;

  /// Si el guardado está en curso.
  bool saving = false;

  /// Si ya hay un monto escrito.
  bool get hasAmount => _amount.value > 0;

  /// Si ya hay una categoría elegida.
  bool get hasCategory => categoryId != null;

  /// Escribe una tecla de dígitos en el monto.
  void press(String key) => _amount = _amount.press(key);

  /// Borra el último dígito del monto.
  void backspace() => _amount = _amount.backspace();

  /// Cambia la dirección y limpia la categoría y el atajo elegido.
  void setDirection(MovementDirection direction) {
    if (direction == _direction) {
      return;
    }
    _direction = direction;
    categoryId = null;
    _selectedShortcutId = null;
  }

  /// Carga la categoría y la cuenta de un atajo, sin escribir el monto.
  void loadShortcut(Shortcut shortcut) {
    _selectedShortcutId = shortcut.id;
    categoryId = shortcut.categoryId;
    final accountId = shortcut.accountId;
    if (accountId != null) {
      _accountId = accountId;
    }
  }

  /// Carga un atajo y deja el monto vacío para escribir uno nuevo.
  void loadShortcutForAnotherAmount(Shortcut shortcut) {
    loadShortcut(shortcut);
    _amount = const AmountInput();
  }

  /// Fija la cuenta y la fecha elegidas en la hoja.
  void setAccountDate({required DateTime date, String? accountId}) {
    _accountId = accountId;
    _date = date;
  }

  /// La cuenta a usar: la elegida, la última usada o la primera.
  String? resolveAccountId(
    List<Account> accounts, {
    String? lastUsedAccountId,
  }) {
    final selected = _accountId;
    if (selected != null) {
      return selected;
    }
    if (lastUsedAccountId != null &&
        accounts.any((account) => account.id == lastUsedAccountId)) {
      return lastUsedAccountId;
    }
    return accounts.isEmpty ? null : accounts.first.id;
  }

  /// Si ya se puede guardar con la [accountId] resuelta.
  bool canSave(String? accountId) =>
      _amount.value > 0 && accountId != null && categoryId != null && !saving;

  /// Texto con lo que falta para guardar, o `null` si ya está todo.
  String? missingText(String? accountId) {
    final missing = <String>[
      if (_amount.value == 0) 'el monto',
      if (accountId == null) 'la cuenta',
      if (categoryId == null) 'la categoría',
    ];
    if (missing.isEmpty) {
      return null;
    }
    return 'Falta ${_joinPhrases(missing)}.';
  }
}
