import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mi_plata/app/theme/app_accent.dart';
import 'package:mi_plata/app/theme/theme_preferences.dart';
import 'package:mi_plata/app/theme/theme_providers.dart';
import 'package:mi_plata/app/theme/theme_repository.dart';
import 'package:mi_plata/core/config/config_providers.dart';
import 'package:mi_plata/features/auth/application/auth_providers.dart';
import 'package:mi_plata/features/auth/domain/auth_session_state.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/auth_test_support.dart';
import 'support/supabase_test_support.dart';
import 'support/theme_test_support.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(defaultThemePreferences);
  });

  group('accentFromHex', () {
    test('devuelve la opción de la paleta que coincide', () {
      expect(accentFromHex('#0F766E').name, 'Petróleo');
    });

    test('ignora mayúsculas y espacios', () {
      expect(accentFromHex('  #b4532a ').name, 'Terracota');
    });

    test('si el hex no está en la paleta usa el de por defecto', () {
      expect(accentFromHex('#123456').hex, defaultAccentHex);
      expect(accentFromHex('').hex, defaultAccentHex);
      expect(accentFromHex(null).hex, defaultAccentHex);
    });
  });

  group('themeModeFromCode', () {
    test('traduce los tres códigos guardados', () {
      expect(themeModeFromCode('claro'), ThemeMode.light);
      expect(themeModeFromCode('oscuro'), ThemeMode.dark);
      expect(themeModeFromCode('automatico'), ThemeMode.system);
    });

    test('un código desconocido o nulo cae en automático', () {
      expect(themeModeFromCode('otro'), ThemeMode.system);
      expect(themeModeFromCode(null), ThemeMode.system);
    });

    test('themeModeToCode es la vuelta de themeModeFromCode', () {
      for (final mode in ThemeMode.values) {
        expect(themeModeFromCode(themeModeToCode(mode)), mode);
      }
    });
  });

  group('SharedPreferencesThemeStorage', () {
    test('guarda y lee el color y el modo', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = SharedPreferencesThemeStorage(
        await SharedPreferences.getInstance(),
      );

      expect(storage.readAccentHex(), isNull);
      expect(storage.readThemeModeCode(), isNull);

      await storage.writeAccentHex('#4D7C0F');
      await storage.writeThemeModeCode('oscuro');

      expect(storage.readAccentHex(), '#4D7C0F');
      expect(storage.readThemeModeCode(), 'oscuro');
    });

    test('parte de lo que ya estaba guardado', () async {
      SharedPreferences.setMockInitialValues({
        'accent_color': '#9D174D',
        'theme_mode': 'claro',
      });
      final storage = SharedPreferencesThemeStorage(
        await SharedPreferences.getInstance(),
      );

      expect(storage.readAccentHex(), '#9D174D');
      expect(storage.readThemeModeCode(), 'claro');
    });
  });

  group('SupabaseThemePreferencesRepository', () {
    late MockSupabaseGateway gateway;
    late SupabaseThemePreferencesRepository repository;

    setUp(() {
      gateway = MockSupabaseGateway();
      repository = SupabaseThemePreferencesRepository(gateway);
    });

    test('fetch lee la fila de profiles y la mapea', () async {
      when(
        () => gateway.select(
          'profiles',
          orderBy: 'created_at',
          ascending: true,
          limit: 1,
        ),
      ).thenAnswer(
        (_) async => [
          {'accent_color': '#9D174D', 'theme_mode': 'oscuro'},
        ],
      );

      final preferences = await repository.fetch();

      expect(preferences.accentHex, '#9D174D');
      expect(preferences.themeMode, ThemeMode.dark);
      expect(preferences.accent, const Color(0xFF9D174D));
    });

    test('fetch sin filas devuelve las preferencias por defecto', () async {
      when(
        () => gateway.select(
          'profiles',
          orderBy: 'created_at',
          ascending: true,
          limit: 1,
        ),
      ).thenAnswer((_) async => []);

      final preferences = await repository.fetch();

      expect(preferences, defaultThemePreferences);
    });

    test('save hace updateById con el color y el modo', () async {
      when(() => gateway.updateById('profiles', 'u-1', any()))
          .thenAnswer((_) async {});

      await repository.save(
        userId: 'u-1',
        preferences: const ThemePreferences(
          accentHex: '#0F766E',
          themeMode: ThemeMode.light,
        ),
      );

      final values =
          verify(() => gateway.updateById('profiles', 'u-1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values, {'accent_color': '#0F766E', 'theme_mode': 'claro'});
    });
  });

  group('AppThemeController', () {
    test('arranca con lo que hay guardado en el teléfono', () {
      final auth = FakeAuthRepository(
        initial: const AuthSessionState.signedOut(),
      );
      addTearDown(auth.dispose);

      final container = ProviderContainer(
        overrides: [
          supabaseConfiguredProvider.overrideWithValue(false),
          authRepositoryProvider.overrideWithValue(auth.repository),
          themePreferencesStorageProvider.overrideWithValue(
            FakeThemePreferencesStorage(
              accentHex: '#4D7C0F',
              themeModeCode: 'oscuro',
            ),
          ),
          themePreferencesRepositoryProvider.overrideWithValue(
            FakeThemePreferencesRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final state = container.read(appThemeProvider);

      expect(state.accentHex, '#4D7C0F');
      expect(state.themeMode, ThemeMode.dark);
      expect(state.accent, const Color(0xFF4D7C0F));
    });

    test('setThemeMode guarda local y en el servidor', () async {
      final storage = FakeThemePreferencesStorage();
      final repository = MockThemePreferencesRepository();
      final auth = FakeAuthRepository(
        initial: const AuthSessionState.signedIn(
          email: 'ana@ejemplo.com',
          userId: 'u-1',
        ),
      );
      addTearDown(auth.dispose);
      when(repository.fetch).thenAnswer((_) async => defaultThemePreferences);
      when(
        () => repository.save(
          userId: any(named: 'userId'),
          preferences: any(named: 'preferences'),
        ),
      ).thenAnswer((_) async {});

      final container = ProviderContainer(
        overrides: [
          supabaseConfiguredProvider.overrideWithValue(true),
          authRepositoryProvider.overrideWithValue(auth.repository),
          themePreferencesStorageProvider.overrideWithValue(storage),
          themePreferencesRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      // Fuerza a construir el controlador (y su jalado inicial del servidor).
      container.read(appThemeProvider);
      await pumpEventQueue();

      container.read(appThemeProvider.notifier).setThemeMode(ThemeMode.dark);
      container.read(appThemeProvider.notifier).setAccentHex('#9D174D');
      await pumpEventQueue();

      expect(storage.readThemeModeCode(), 'oscuro');
      expect(storage.readAccentHex(), '#9D174D');
      verify(
        () => repository.save(
          userId: 'u-1',
          preferences: const ThemePreferences(
            accentHex: '#9D174D',
            themeMode: ThemeMode.dark,
          ),
        ),
      ).called(1);
    });
  });
}
