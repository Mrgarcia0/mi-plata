import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_accent.dart' as accent_utils;
import 'package:mi_plata/app/theme/app_colors.dart';

/// Los tokens del tema actual.
///
/// Se registran como [ThemeExtension] para poder leerlos desde cualquier
/// widget con `context.tokens`, sin fijar colores a mano en las pantallas.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const new({
    required this.brightness,
    required this.colors,
    required this.accent,
    required this.onAccent,
    required this.accentTint,
    required this.accentOnSurface,
  });

  /// Los tokens del modo [brightness] con el color principal [accent].
  factory from({required Brightness brightness, required Color accent}) {
    final colors = AppColors.forBrightness(brightness);
    return AppTokens(
      brightness: brightness,
      colors: colors,
      accent: accent,
      onAccent: const Color(0xFFFFFFFF),
      accentTint: accent_utils.accentTint(accent, brightness: brightness),
      accentOnSurface: accent_utils.accentOnSurface(
        accent,
        brightness: brightness,
        background: colors.card,
      ),
    );
  }

  /// Brillo actual.
  final Brightness brightness;

  /// Colores base (claro u oscuro).
  final AppColors colors;

  /// Color principal elegido por el usuario.
  final Color accent;

  /// Color del texto e íconos que van encima del color principal.
  final Color onAccent;

  /// Tinte del color principal sobre la tarjeta.
  final Color accentTint;

  /// El color principal listo para usar como texto o ícono sobre la tarjeta.
  final Color accentOnSurface;

  /// Si el tema actual es oscuro.
  bool get isDark => brightness == Brightness.dark;

  @override
  AppTokens copyWith({
    Brightness? brightness,
    AppColors? colors,
    Color? accent,
    Color? onAccent,
    Color? accentTint,
    Color? accentOnSurface,
  }) {
    return AppTokens(
      brightness: brightness ?? this.brightness,
      colors: colors ?? this.colors,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentTint: accentTint ?? this.accentTint,
      accentOnSurface: accentOnSurface ?? this.accentOnSurface,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) {
      return this;
    }
    return AppTokens(
      brightness: t < 0.5 ? brightness : other.brightness,
      colors: t < 0.5 ? colors : other.colors,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      onAccent: Color.lerp(onAccent, other.onAccent, t) ?? onAccent,
      accentTint: Color.lerp(accentTint, other.accentTint, t) ?? accentTint,
      accentOnSurface:
          Color.lerp(accentOnSurface, other.accentOnSurface, t) ??
          accentOnSurface,
    );
  }
}

/// Acceso corto a los tokens del tema desde un widget.
extension AppTokensContext on BuildContext {
  /// Los tokens de color del tema actual.
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}
