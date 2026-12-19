import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/utils/money.dart';

void main() {
  group('formatCop', () {
    test('formats positive amounts with dot thousands separator', () {
      expect(formatCop(0), r'$0');
      expect(formatCop(999), r'$999');
      expect(formatCop(1000), r'$1.000');
      expect(formatCop(412000), r'$412.000');
    });

    test('formats negative amounts with the minus sign before the symbol', () {
      const minus = '\u2212';
      expect(formatCop(-46900), '$minus\$46.900');
      expect(formatCop(-1), '$minus\$1');
      expect(formatCop(-1000), '$minus\$1.000');
    });

    test('formats large amounts grouping every three digits', () {
      expect(formatCop(1234567890), r'$1.234.567.890');
      expect(formatCop(1000000000000), r'$1.000.000.000.000');
      expect(formatCop(-987654321), r'−$987.654.321');
    });
  });
}
