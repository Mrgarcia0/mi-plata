/// Máximo de dígitos que admite el monto (para no desbordar los pesos).
const int kMaxAmountDigits = 12;

/// Arma el monto de un movimiento con el teclado propio.
///
/// El monto siempre es un entero de pesos. Los ceros a la izquierda no se
/// guardan y no se pueden pasar de [kMaxAmountDigits] dígitos.
class AmountInput {
  const new([this.digits = '']);

  /// Los dígitos escritos, sin ceros a la izquierda. Vacío significa cero.
  final String digits;

  /// El monto en pesos.
  int get value => digits.isEmpty ? 0 : int.parse(digits);

  /// Si todavía no se ha escrito nada.
  bool get isEmpty => digits.isEmpty;

  /// Agrega una tecla: un dígito (`1`-`9`, `0`) o `000`.
  ///
  /// Si al agregarla se pasa del límite de dígitos, la tecla no hace nada.
  AmountInput press(String key) {
    assert(
      key == '000' || (key.length == 1 && int.tryParse(key) != null),
      'Tecla no válida: $key',
    );
    if (digits.length + key.length > kMaxAmountDigits) {
      return this;
    }
    final raw = digits + key;
    final trimmed = raw.replaceFirst(RegExp('^0+'), '');
    return AmountInput(trimmed);
  }

  /// Borra el último dígito.
  AmountInput backspace() {
    if (digits.isEmpty) {
      return this;
    }
    return AmountInput(digits.substring(0, digits.length - 1));
  }
}
