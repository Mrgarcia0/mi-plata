import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mi_plata/app/theme/app_accent.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Código guardado para el modo claro.
const String themeModeCodeLight = 'claro';

/// Código guardado para el modo oscuro.
const String themeModeCodeDark = 'oscuro';

/// Código guardado para el modo automático (el que trae el sistema).
const String themeModeCodeSystem = 'automatico';

/// Traduce el texto guardado en la base de datos a un [ThemeMode].
///
/// Cualquier valor desconocido cae en automático.
ThemeMode themeModeFromCode(String? code) => switch (code) {
  themeModeCodeLight => ThemeMode.light,
  themeModeCodeDark => ThemeMode.dark,
  _ => ThemeMode.system,
};

/// Traduce un [ThemeMode] al texto que se guarda.
String themeModeToCode(ThemeMode mode) => switch (mode) {
  ThemeMode.light => themeModeCodeLight,
  ThemeMode.dark => themeModeCodeDark,
  ThemeMode.system => themeModeCodeSystem,
};

/// Las preferencias de tema: el color principal y el modo.
@immutable
class ThemePreferences {
  const new({required this.accentHex, required this.themeMode});

  /// Hex del color principal (por ejemplo `#C2410C`).
  final String accentHex;

  /// Modo de tema elegido.
  final ThemeMode themeMode;

  /// El color principal ya resuelto contra la paleta (si el hex guardado no
  /// está en la paleta, devuelve el de por defecto).
  Color get accent => accentFromHex(accentHex).color;

  /// Una copia con los campos que se pasen cambiados.
  ThemePreferences copyWith({String? accentHex, ThemeMode? themeMode}) {
    return ThemePreferences(
      accentHex: accentHex ?? this.accentHex,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ThemePreferences &&
        other.accentHex == accentHex &&
        other.themeMode == themeMode;
  }

  @override
  int get hashCode => Object.hash(accentHex, themeMode);
}

/// Las preferencias de por defecto: Naranja barro y modo automático.
const ThemePreferences defaultThemePreferences = ThemePreferences(
  accentHex: defaultAccentHex,
  themeMode: ThemeMode.system,
);

/// Guarda y lee las preferencias en el propio teléfono, sin red.
///
/// Así la app arranca ya con el tema correcto y no parpadea mientras llega la
/// respuesta de Supabase.
abstract interface class ThemePreferencesStorage {
  /// Hex del color principal guardado, o `null` si nunca se guardó.
  String? readAccentHex();

  /// Código del modo guardado, o `null` si nunca se guardó.
  String? readThemeModeCode();

  /// Guarda el hex del color principal.
  Future<void> writeAccentHex(String hex);

  /// Guarda el código del modo.
  Future<void> writeThemeModeCode(String code);
}

/// Implementación real sobre `shared_preferences`.
class SharedPreferencesThemeStorage implements ThemePreferencesStorage {
  new(this._preferences);

  final SharedPreferences _preferences;

  static const String _accentKey = 'accent_color';
  static const String _themeModeKey = 'theme_mode';

  @override
  String? readAccentHex() => _preferences.getString(_accentKey);

  @override
  String? readThemeModeCode() => _preferences.getString(_themeModeKey);

  @override
  Future<void> writeAccentHex(String hex) async {
    await _preferences.setString(_accentKey, hex);
  }

  @override
  Future<void> writeThemeModeCode(String code) async {
    await _preferences.setString(_themeModeKey, code);
  }
}
