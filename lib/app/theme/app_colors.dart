import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Razón de contraste WCAG entre dos colores (de 1:1 a 21:1).
///
/// Se usa para revisar que todo texto llegue al menos a 4.5:1 contra su fondo.
/// `computeLuminance` ya entrega la luminancia relativa que define el
/// estándar, así que no hace falta convertir los canales a mano.
double contrastRatio(Color a, Color b) {
  final luminanceA = a.computeLuminance();
  final luminanceB = b.computeLuminance();
  final lighter = math.max(luminanceA, luminanceB);
  final darker = math.min(luminanceA, luminanceB);
  return (lighter + 0.05) / (darker + 0.05);
}

/// Colores base de la app en cada modo.
///
/// Son los tokens que usan todas las pantallas: ningún widget debe fijar un
/// color a mano. El color principal (el que elige el usuario) vive aparte, en
/// `app_accent.dart`.
@immutable
class AppColors {
  const new({
    required this.brightness,
    required this.background,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.divider,
    required this.controlBorder,
    required this.positive,
    required this.segmentTrack,
  });

  /// Modo al que pertenecen estos colores.
  final Brightness brightness;

  /// Fondo de pantalla.
  final Color background;

  /// Fondo de tarjetas y controles.
  final Color card;

  /// Texto principal.
  final Color textPrimary;

  /// Texto secundario.
  final Color textSecondary;

  /// Borde de las tarjetas (1 px).
  final Color border;

  /// Divisor entre filas (1 px).
  final Color divider;

  /// Borde de los controles (campos y fichas sin elegir).
  final Color controlBorder;

  /// El color de los ingresos (positivo).
  final Color positive;

  /// Fondo del selector segmentado (Gasto / Ingreso).
  final Color segmentTrack;

  /// Si estos colores corresponden al modo oscuro.
  bool get isDark => brightness == Brightness.dark;

  /// Colores del modo claro.
  static const AppColors light = AppColors(
    brightness: Brightness.light,
    background: Color(0xFFF6F5F2),
    card: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1B1A17),
    textSecondary: Color(0xFF5F5B54),
    border: Color(0xFFE3E0DA),
    divider: Color(0xFFEFECE6),
    controlBorder: Color(0xFFD6D2CB),
    positive: Color(0xFF15803D),
    segmentTrack: Color(0xFFEDEAE4),
  );

  /// Colores del modo oscuro.
  static const AppColors dark = AppColors(
    brightness: Brightness.dark,
    background: Color(0xFF151412),
    card: Color(0xFF211F1C),
    textPrimary: Color(0xFFF4F2EE),
    textSecondary: Color(0xFFB5B0A7),
    border: Color(0xFF34312C),
    divider: Color(0xFF2C2A26),
    controlBorder: Color(0xFF4A4741),
    positive: Color(0xFF4ADE80),
    segmentTrack: Color(0xFF2A2824),
  );

  /// Los colores que corresponden a [brightness].
  static AppColors forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}
