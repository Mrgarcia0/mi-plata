import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_colors.dart';

/// Un color principal que el usuario puede elegir.
@immutable
class AccentOption {
  const new({required this.name, required this.hex, required this.color});

  /// Nombre en español, para mostrar en "Mi app".
  final String name;

  /// Valor guardado en la base de datos (por ejemplo `#C2410C`).
  final String hex;

  /// El color en sí.
  final Color color;
}

/// Los 6 colores principales disponibles. El primero es el de por defecto.
const List<AccentOption> accentPalette = [
  AccentOption(name: 'Naranja barro', hex: '#C2410C', color: Color(0xFFC2410C)),
  AccentOption(name: 'Terracota', hex: '#B4532A', color: Color(0xFFB4532A)),
  AccentOption(name: 'Mostaza', hex: '#A16207', color: Color(0xFFA16207)),
  AccentOption(name: 'Oliva', hex: '#4D7C0F', color: Color(0xFF4D7C0F)),
  AccentOption(name: 'Petróleo', hex: '#0F766E', color: Color(0xFF0F766E)),
  AccentOption(name: 'Ciruela', hex: '#9D174D', color: Color(0xFF9D174D)),
];

/// Hex del color principal por defecto (Naranja barro).
const String defaultAccentHex = '#C2410C';

/// Color principal por defecto.
const Color defaultAccentColor = Color(0xFFC2410C);

/// Devuelve la opción de la paleta cuyo hex coincide con [hex] (sin importar
/// mayúsculas ni espacios). Si el valor no está en la paleta, devuelve la de
/// por defecto.
AccentOption accentFromHex(String? hex) {
  final normalized = hex?.trim().toUpperCase();
  for (final option in accentPalette) {
    if (option.hex == normalized) {
      return option;
    }
  }
  return accentPalette.first;
}

/// "Tinte" del color principal: una mezcla del color con el de la tarjeta, al
/// 12% en claro y al 22% en oscuro. Se usa para fondos de avisos y fichas
/// elegidas.
Color accentTint(Color accent, {required Brightness brightness}) {
  final ratio = brightness == Brightness.dark ? 0.22 : 0.12;
  final card = AppColors.forBrightness(brightness).card;
  return Color.lerp(card, accent, ratio)!;
}

/// El color principal listo para escribir o pintar un ícono encima del fondo.
///
/// En modo claro es el mismo color principal. En modo oscuro los tonos de la
/// paleta quedan muy cerca del fondo, así que se aclara lo justo para que el
/// texto llegue a 4.5:1 de contraste.
Color accentOnSurface(
  Color accent, {
  required Brightness brightness,
  required Color background,
}) {
  if (brightness == Brightness.light) {
    return accent;
  }
  if (contrastRatio(accent, background) >= 4.5) {
    return accent;
  }
  for (var step = 1; step <= 20; step++) {
    final candidate = Color.lerp(accent, const Color(0xFFFFFFFF), step * 0.05)!;
    if (contrastRatio(candidate, background) >= 4.5) {
      return candidate;
    }
  }
  return const Color(0xFFFFFFFF);
}
