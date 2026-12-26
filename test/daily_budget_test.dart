import 'package:flutter_test/flutter_test.dart';

import 'package:mi_plata/core/utils/dates.dart';
import 'package:mi_plata/features/inicio/domain/daily_budget.dart';

void main() {
  group('lastDayOfMonth', () {
    test('devuelve 31 para un mes de 31 días', () {
      expect(lastDayOfMonth(DateTime(2025, 1, 10)).day, 31);
      expect(lastDayOfMonth(DateTime(2025, 12)).day, 31);
    });

    test('devuelve 30 para un mes de 30 días', () {
      expect(lastDayOfMonth(DateTime(2025, 4, 10)).day, 30);
      expect(lastDayOfMonth(DateTime(2025, 6, 30)).day, 30);
    });

    test('devuelve 28 en febrero de un año no bisiesto', () {
      expect(lastDayOfMonth(DateTime(2025, 2, 10)).day, 28);
    });

    test('devuelve 29 en febrero de un año bisiesto', () {
      expect(lastDayOfMonth(DateTime(2024, 2, 10)).day, 29);
    });
  });

  group('dailyBudget', () {
    test('reparte entre 31 días en un mes de 31', () {
      expect(dailyBudget(31000, now: DateTime(2025)), 1000);
    });

    test('reparte entre 30 días en un mes de 30', () {
      expect(dailyBudget(30000, now: DateTime(2025, 4)), 1000);
    });

    test('reparte entre 28 días en febrero no bisiesto', () {
      expect(dailyBudget(28000, now: DateTime(2025, 2)), 1000);
    });

    test('reparte entre 29 días en febrero bisiesto', () {
      expect(dailyBudget(29000, now: DateTime(2024, 2)), 1000);
    });

    test('el último día del mes divide entre 1 (incluye hoy)', () {
      expect(dailyBudget(5000, now: DateTime(2025, 1, 31)), 5000);
      expect(dailyBudget(5000, now: DateTime(2025, 4, 30)), 5000);
      expect(dailyBudget(5000, now: DateTime(2025, 2, 28)), 5000);
    });

    test('cuenta los días que faltan incluyendo hoy', () {
      // El 29 de enero quedan 3 días: 29, 30 y 31.
      expect(dailyBudget(3000, now: DateTime(2025, 1, 29)), 1000);
      // El 30 de abril quedan 1 día.
      expect(dailyBudget(3000, now: DateTime(2025, 4, 30)), 3000);
    });

    test('trunca hacia abajo cuando no reparte exacto', () {
      expect(dailyBudget(100, now: DateTime(2025, 1, 31)), 100);
      expect(dailyBudget(100, now: DateTime(2025, 1, 30)), 50);
      expect(dailyBudget(100, now: DateTime(2025)), 3);
    });

    test('devuelve 0 si no queda plata o el mes se acabó', () {
      expect(dailyBudget(0, now: DateTime(2025)), 0);
      expect(dailyBudget(-100, now: DateTime(2025)), 0);
    });
  });
}
