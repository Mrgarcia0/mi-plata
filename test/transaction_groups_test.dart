import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mi_plata/features/movimientos/domain/transaction_groups.dart';

/// Movimiento de prueba en el instante [occurredAt].
Transaction _tx(DateTime occurredAt, {String id = 'tx'}) => Transaction(
  id: id,
  userId: 'u-1',
  accountId: 'acc-1',
  amount: 1000,
  direction: MovementDirection.gasto,
  occurredAt: occurredAt,
);

void main() {
  group('groupTransactionsByDay', () {
    test('sin movimientos no hay grupos', () {
      final groups = groupTransactionsByDay(
        const [],
        now: DateTime(2026, 12, 22, 10),
      );

      expect(groups, isEmpty);
    });

    test('rotula Hoy y Ayer', () {
      final now = DateTime(2026, 12, 22, 10);
      final groups = groupTransactionsByDay([
        _tx(DateTime(2026, 12, 22, 9), id: 'hoy'),
        _tx(DateTime(2026, 12, 21, 9), id: 'ayer'),
      ], now: now);

      expect(groups.map((group) => group.label), ['Hoy', 'Ayer']);
      expect(groups.first.transactions.single.id, 'hoy');
      expect(groups.last.transactions.single.id, 'ayer');
    });

    test('para días más viejos usa la fecha', () {
      final groups = groupTransactionsByDay([
        _tx(DateTime(2026, 12, 20, 9)),
      ], now: DateTime(2026, 12, 22, 10));

      expect(groups.single.label, '20 de diciembre');
      expect(groups.single.day, DateTime(2026, 12, 20));
    });

    test('incluye el año cuando el día es de otro año', () {
      final groups = groupTransactionsByDay([
        _tx(DateTime(2025, 1, 3, 9)),
      ], now: DateTime(2026, 12, 22, 10));

      expect(groups.single.label, '3 de enero de 2025');
    });

    test('ordena los días del más nuevo al más viejo', () {
      final groups = groupTransactionsByDay([
        _tx(DateTime(2026, 12, 20), id: 'viejo'),
        _tx(DateTime(2026, 12, 22), id: 'nuevo'),
        _tx(DateTime(2026, 12, 21), id: 'medio'),
      ], now: DateTime(2026, 12, 22, 23));

      expect(groups.map((group) => group.day.day), [22, 21, 20]);
    });

    test('dentro de un día ordena del más nuevo al más viejo', () {
      final groups = groupTransactionsByDay([
        _tx(DateTime(2026, 12, 22, 8), id: 'manana'),
        _tx(DateTime(2026, 12, 22, 20), id: 'noche'),
        _tx(DateTime(2026, 12, 22, 13), id: 'tarde'),
      ], now: DateTime(2026, 12, 22, 23));

      expect(groups.single.transactions.map((t) => t.id), [
        'noche',
        'tarde',
        'manana',
      ]);
    });

    test('parte en dos cuando se cruza la medianoche local', () {
      // 23:58 y 00:05 (hora local) son días distintos: el cambio de día es a
      // la medianoche local (en la app, la de America/Bogota).
      final groups = groupTransactionsByDay([
        _tx(DateTime(2026, 12, 22, 0, 5), id: 'madrugada'),
        _tx(DateTime(2026, 12, 21, 23, 58), id: 'noche'),
      ], now: DateTime(2026, 12, 22, 0, 30));

      expect(groups.length, 2);
      expect(groups.first.label, 'Hoy');
      expect(groups.first.transactions.single.id, 'madrugada');
      expect(groups.last.label, 'Ayer');
      expect(groups.last.transactions.single.id, 'noche');
    });

    test('agrupa por el día local, no por el día UTC', () {
      // Instante guardado en UTC que, en hora local, puede caer en otro día.
      // El grupo tiene que seguir al día local, que es el que ve la persona.
      final occurredAt = DateTime.utc(2026, 12, 22, 23, 30);
      final local = occurredAt.toLocal();
      final localDay = DateTime(local.year, local.month, local.day);

      final groups = groupTransactionsByDay([
        _tx(occurredAt),
      ], now: DateTime(local.year, local.month, local.day, 23, 30));

      expect(groups.single.day, localDay);
      expect(groups.single.label, 'Hoy');
    });
  });
}
