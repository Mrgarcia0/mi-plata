import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/features/deteccion/domain/amount_parser.dart';

import 'fixtures/deteccion_fixtures.dart';

void main() {
  group('parseAmount entiende los formatos', () {
    amountSamples.forEach((text, expected) {
      test('lee "$text" como $expected', () {
        expect(parseAmount(text), expected);
      });
    });
  });

  group('parseAmount no confunde otras cosas con un monto', () {
    for (final text in nonAmountSamples) {
      test('no lee "$text"', () {
        expect(parseAmount(text), isNull);
      });
    }
  });
}
