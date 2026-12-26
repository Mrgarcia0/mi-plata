import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_accent.dart';
import 'package:mi_plata/app/theme/app_colors.dart';

void main() {
  const white = Color(0xFFFFFFFF);

  test('contrastRatio devuelve 21 entre blanco y negro', () {
    expect(contrastRatio(const Color(0xFF000000), white), closeTo(21, 0.01));
    expect(contrastRatio(white, white), closeTo(1, 0.01));
  });

  group('paleta de colores principales', () {
    test('cada color contrasta al menos 4.5:1 con texto blanco', () {
      for (final option in accentPalette) {
        expect(
          contrastRatio(option.color, white),
          greaterThanOrEqualTo(4.5),
          reason: '${option.name} no llega a 4.5:1 con texto blanco',
        );
      }
    });
  });

  group('tokens de color', () {
    for (final colors in [AppColors.light, AppColors.dark]) {
      final mode = colors.isDark ? 'oscuro' : 'claro';

      test('el texto principal contrasta con el fondo en modo $mode', () {
        expect(
          contrastRatio(colors.textPrimary, colors.background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(colors.textPrimary, colors.card),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('el texto secundario contrasta con el fondo en modo $mode', () {
        expect(
          contrastRatio(colors.textSecondary, colors.background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(colors.textSecondary, colors.card),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('el color de los ingresos contrasta con el fondo en modo $mode', () {
        expect(
          contrastRatio(colors.positive, colors.background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(colors.positive, colors.card),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  });
}
