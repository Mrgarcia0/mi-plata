import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/features/movimientos/domain/amount_input.dart';

void main() {
  group('AmountInput', () {
    test('arranca en cero y vacío', () {
      const input = AmountInput();

      expect(input.value, 0);
      expect(input.isEmpty, isTrue);
      expect(input.digits, isEmpty);
    });

    test('arma el monto con las teclas 1-9 y 0', () {
      var input = const AmountInput();
      for (final key in ['4', '1', '2', '0', '0', '0']) {
        input = input.press(key);
      }

      expect(input.digits, '412000');
      expect(input.value, 412000);
      expect(input.isEmpty, isFalse);
    });

    test('la tecla 000 agrega tres ceros de una sola vez', () {
      final input = const AmountInput().press('5').press('000');

      expect(input.digits, '5000');
      expect(input.value, 5000);
    });

    test('no guarda ceros a la izquierda', () {
      final input = const AmountInput().press('0').press('0').press('7');

      expect(input.digits, '7');
      expect(input.value, 7);
    });

    test('un 000 al inicio tampoco deja ceros a la izquierda', () {
      final input = const AmountInput().press('000').press('1');

      expect(input.digits, '1');
      expect(input.value, 1);
    });

    test('borra el último dígito', () {
      final input = const AmountInput().press('1').press('2').press('3');

      expect(input.backspace().value, 12);
      expect(input.backspace().backspace().value, 1);
    });

    test('borrar en un monto vacío lo deja en cero', () {
      final input = const AmountInput().backspace();

      expect(input.isEmpty, isTrue);
      expect(input.value, 0);
    });

    test('borrar todo deja el monto en cero', () {
      var input = const AmountInput().press('9').press('9');
      input = input.backspace();
      input = input.backspace();

      expect(input.value, 0);
      expect(input.isEmpty, isTrue);
    });

    test('no pasa del límite de dígitos', () {
      var input = const AmountInput();
      for (var i = 0; i < kMaxAmountDigits; i++) {
        input = input.press('9');
      }

      expect(input.digits.length, kMaxAmountDigits);

      // Una tecla más no cambia nada...
      expect(input.press('9').digits, input.digits);
      // ...ni la tecla 000, que pasaría de tres dígitos de golpe.
      expect(input.press('000').digits, input.digits);
    });

    test('todavía admite teclas mientras no llegue al límite', () {
      var input = const AmountInput();
      for (var i = 0; i < kMaxAmountDigits - 1; i++) {
        input = input.press('9');
      }

      final after = input.press('8');

      expect(after.digits.length, kMaxAmountDigits);
      expect(after.digits.endsWith('8'), isTrue);
    });
  });
}
