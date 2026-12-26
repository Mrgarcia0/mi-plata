import 'package:mi_plata/app/theme/theme_preferences.dart';
import 'package:mi_plata/app/theme/theme_repository.dart';
import 'package:mocktail/mocktail.dart';

/// Doble de prueba del repositorio de preferencias de tema. No toca Supabase.
class MockThemePreferencesRepository extends Mock
    implements ThemePreferencesRepository;

/// Almacenamiento local simulado, en memoria.
///
/// Sirve para probar que el tema se guarda y se lee del teléfono sin depender
/// de `shared_preferences` de verdad.
class FakeThemePreferencesStorage implements ThemePreferencesStorage {
  new({this.accentHex, this.themeModeCode});

  /// Hex guardado, o `null` si nunca se guardó.
  String? accentHex;

  /// Código de modo guardado, o `null` si nunca se guardó.
  String? themeModeCode;

  @override
  String? readAccentHex() => accentHex;

  @override
  String? readThemeModeCode() => themeModeCode;

  @override
  Future<void> writeAccentHex(String hex) async => accentHex = hex;

  @override
  Future<void> writeThemeModeCode(String code) async => themeModeCode = code;
}

/// Repositorio simulado en memoria: devuelve y recuerda las preferencias.
class FakeThemePreferencesRepository implements ThemePreferencesRepository {
  new({this.preferences = defaultThemePreferences});

  /// Las preferencias que devuelve [fetch].
  ThemePreferences preferences;

  /// Lo último que se guardó, o `null` si nunca se llamó a [save].
  ThemePreferences? saved;

  /// Id del usuario con el que se guardó por última vez.
  String? savedUserId;

  @override
  Future<ThemePreferences> fetch() async => preferences;

  @override
  Future<void> save({
    required String userId,
    required ThemePreferences preferences,
  }) async {
    this.preferences = preferences;
    saved = preferences;
    savedUserId = userId;
  }
}
