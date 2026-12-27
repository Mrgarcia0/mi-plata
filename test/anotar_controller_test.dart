import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/anotar_controller.dart';

Account _account({String id = 'acc-1', String name = 'Cuenta'}) =>
    Account(id: id, userId: 'u-1', name: name, kind: AccountKind.efectivo);

Shortcut _shortcut({
  String id = 'sh-1',
  String name = 'Almuerzo',
  MovementDirection direction = MovementDirection.gasto,
  int? amount,
  String? categoryId,
  String? accountId,
}) => Shortcut(
  id: id,
  userId: 'u-1',
  name: name,
  direction: direction,
  amount: amount,
  categoryId: categoryId,
  accountId: accountId,
);

void main() {
  group('qué falta para guardar', () {
    test('con todo vacío pide monto, cuenta y categoría', () {
      final controller = AnotarController(now: DateTime(2026));

      expect(
        controller.missingText(null),
        'Falta el monto, la cuenta y la categoría.',
      );
    });

    test('une dos faltantes con "y"', () {
      final controller = AnotarController(now: DateTime(2026))..press('5');

      expect(controller.missingText(null), 'Falta la cuenta y la categoría.');
    });

    test('solo falta la categoría cuando hay monto y cuenta', () {
      final controller = AnotarController(now: DateTime(2026))..press('5');

      expect(controller.missingText('acc-1'), 'Falta la categoría.');
    });

    test('no falta nada cuando hay monto, cuenta y categoría', () {
      final controller = AnotarController(now: DateTime(2026))
        ..press('5')
        ..categoryId = 'cat-1';

      expect(controller.missingText('acc-1'), isNull);
      expect(controller.canSave('acc-1'), isTrue);
    });

    test('no se puede guardar sin cuenta', () {
      final controller = AnotarController(now: DateTime(2026))
        ..press('5')
        ..categoryId = 'cat-1';

      expect(controller.canSave(null), isFalse);
    });
  });

  group('signo del monto según el tipo', () {
    test('un gasto va con el signo menos delante', () {
      expect(
        formatSignedAmount(18000, MovementDirection.gasto),
        '\u2212\$18.000',
      );
    });

    test('un ingreso va con el signo más', () {
      expect(formatSignedAmount(18000, MovementDirection.ingreso), r'+$18.000');
    });
  });

  group('cargar un atajo variable', () {
    test('deja categoría y cuenta listas y no escribe el monto', () {
      final controller = AnotarController(now: DateTime(2026))
        ..press('9')
        ..loadShortcut(_shortcut(categoryId: 'cat-9', accountId: 'acc-9'));

      expect(controller.selectedShortcutId, 'sh-1');
      expect(controller.categoryId, 'cat-9');
      expect(controller.accountId, 'acc-9');
      // El monto ya escrito no se toca al cargar un atajo variable.
      expect(controller.amount, 9);
    });

    test('loadShortcutForAnotherAmount además vacía el monto', () {
      final controller = AnotarController(now: DateTime(2026))
        ..press('9')
        ..loadShortcutForAnotherAmount(
          _shortcut(amount: 18000, categoryId: 'cat-9', accountId: 'acc-9'),
        );

      expect(controller.amount, 0);
      expect(controller.selectedShortcutId, 'sh-1');
      expect(controller.categoryId, 'cat-9');
      expect(controller.accountId, 'acc-9');
    });
  });

  group('cambiar de dirección', () {
    test('limpia la categoría y el atajo elegido', () {
      final controller = AnotarController(now: DateTime(2026))
        ..categoryId = 'cat-1'
        ..loadShortcut(_shortcut(categoryId: 'cat-1', accountId: 'acc-1'))
        ..setDirection(MovementDirection.ingreso);

      expect(controller.direction, MovementDirection.ingreso);
      expect(controller.categoryId, isNull);
      expect(controller.selectedShortcutId, isNull);
    });
  });

  group('resolver la cuenta', () {
    test('prefiere la cuenta elegida', () {
      final controller = AnotarController(now: DateTime(2026))
        ..setAccountDate(accountId: 'acc-2', date: DateTime(2026));
      final accounts = [_account(), _account(id: 'acc-2', name: 'Otra')];

      expect(
        controller.resolveAccountId(accounts, lastUsedAccountId: 'acc-1'),
        'acc-2',
      );
    });

    test('si no hay elegida usa la última usada', () {
      final controller = AnotarController(now: DateTime(2026));
      final accounts = [_account(), _account(id: 'acc-2', name: 'Otra')];

      expect(
        controller.resolveAccountId(accounts, lastUsedAccountId: 'acc-2'),
        'acc-2',
      );
    });

    test('si no hay elegida ni última usada toma la primera', () {
      final controller = AnotarController(now: DateTime(2026));
      final accounts = [_account(), _account(id: 'acc-2', name: 'Otra')];

      expect(controller.resolveAccountId(accounts), 'acc-1');
    });
  });
}
