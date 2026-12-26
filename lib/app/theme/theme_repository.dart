import 'package:mi_plata/app/theme/app_accent.dart';
import 'package:mi_plata/app/theme/theme_preferences.dart';
import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/core/errors/data_exception.dart';

/// Lee y guarda las preferencias de tema del usuario en Supabase.
///
/// Viven en la tabla `profiles` que ya existía (columnas `accent_color` y
/// `theme_mode`). Se abstrae para poder simularlo en las pruebas.
abstract interface class ThemePreferencesRepository {
  /// Las preferencias guardadas del usuario.
  Future<ThemePreferences> fetch();

  /// Guarda las preferencias del usuario.
  Future<void> save({
    required String userId,
    required ThemePreferences preferences,
  });
}

/// Implementación real sobre Supabase.
class SupabaseThemePreferencesRepository implements ThemePreferencesRepository {
  new(this._gateway);

  final SupabaseGateway _gateway;

  static const String _table = 'profiles';
  static const String _accentColumn = 'accent_color';
  static const String _themeModeColumn = 'theme_mode';

  @override
  Future<ThemePreferences> fetch() async {
    try {
      // La seguridad a nivel de fila ya limita el resultado al usuario actual.
      final rows = await _gateway.select(
        _table,
        orderBy: 'created_at',
        ascending: true,
        limit: 1,
      );
      if (rows.isEmpty) {
        return defaultThemePreferences;
      }
      final row = rows.first;
      return ThemePreferences(
        accentHex: row[_accentColumn] as String? ?? defaultAccentHex,
        themeMode: themeModeFromCode(row[_themeModeColumn] as String?),
      );
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<void> save({
    required String userId,
    required ThemePreferences preferences,
  }) async {
    try {
      await _gateway.updateById(_table, userId, {
        _accentColumn: preferences.accentHex,
        _themeModeColumn: themeModeToCode(preferences.themeMode),
      });
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }
}
