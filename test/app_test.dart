import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/app.dart';
import 'package:mi_plata/app/theme/theme_providers.dart';
import 'package:mi_plata/core/config/config_providers.dart';
import 'package:mi_plata/features/auth/application/auth_providers.dart';
import 'package:mi_plata/features/auth/domain/auth_session_state.dart';

import 'support/auth_test_support.dart';
import 'support/theme_test_support.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() {
    auth = FakeAuthRepository(
      initial: const AuthSessionState.signedIn(
        email: 'ana@ejemplo.com',
        userId: 'u-1',
      ),
    );
  });

  tearDown(() => auth.dispose());

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseConfiguredProvider.overrideWithValue(true),
          authRepositoryProvider.overrideWithValue(auth.repository),
          themePreferencesStorageProvider.overrideWithValue(
            FakeThemePreferencesStorage(),
          ),
          themePreferencesRepositoryProvider.overrideWithValue(
            FakeThemePreferencesRepository(),
          ),
        ],
        child: const MiPlataApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the app boots and shows the 4 tabs', (tester) async {
    await pumpApp(tester);

    expect(find.text('Inicio'), findsWidgets);
    expect(find.text('Movimientos'), findsWidgets);
    expect(find.text('Metas'), findsWidgets);
    expect(find.text('Mi app'), findsWidgets);
  });

  testWidgets('the Mi app selector changes the theme mode', (tester) async {
    await pumpApp(tester);

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );

    await tester.tap(find.text('Mi app'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.tap(find.text('Claro'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
  });

  testWidgets('the account email and the sign out button are shown', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Mi app'));
    await tester.pumpAndSettle();

    expect(find.text('ana@ejemplo.com'), findsOneWidget);
    expect(find.text('Cerrar sesión'), findsOneWidget);
  });

  testWidgets('without Supabase configured it explains how to set it up', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseConfiguredProvider.overrideWithValue(false),
          authRepositoryProvider.overrideWithValue(auth.repository),
          themePreferencesStorageProvider.overrideWithValue(
            FakeThemePreferencesStorage(),
          ),
          themePreferencesRepositoryProvider.overrideWithValue(
            FakeThemePreferencesRepository(),
          ),
        ],
        child: const MiPlataApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Falta configurar Supabase'), findsOneWidget);
  });
}
