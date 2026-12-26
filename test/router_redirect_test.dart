import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mi_plata/app/app.dart';
import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/app/theme/theme_providers.dart';
import 'package:mi_plata/core/config/config_providers.dart';
import 'package:mi_plata/features/auth/application/auth_providers.dart';
import 'package:mi_plata/features/auth/domain/auth_session_state.dart';

import 'support/auth_test_support.dart';
import 'support/theme_test_support.dart';

void main() {
  const signedIn = AuthSessionState.signedIn(
    email: 'ana@ejemplo.com',
    userId: 'u-1',
  );

  Future<ProviderContainer> pumpApp(
    WidgetTester tester,
    FakeAuthRepository auth,
  ) async {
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
    return ProviderScope.containerOf(tester.element(find.byType(MiPlataApp)));
  }

  testWidgets('sin sesión la app abre en Entrar', (tester) async {
    final auth = FakeAuthRepository(
      initial: const AuthSessionState.signedOut(),
    );
    addTearDown(auth.dispose);

    await pumpApp(tester, auth);

    expect(find.text('Enviarme el código'), findsOneWidget);
    expect(find.text('Movimientos'), findsNothing);
  });

  testWidgets('con sesión la app abre en las pestañas', (tester) async {
    final auth = FakeAuthRepository(initial: signedIn);
    addTearDown(auth.dispose);

    await pumpApp(tester, auth);

    expect(find.text('Inicio'), findsWidgets);
    expect(find.text('Movimientos'), findsWidgets);
    expect(find.text('Enviarme el código'), findsNothing);
  });

  testWidgets('al iniciar sesión el router lleva a las pestañas', (
    tester,
  ) async {
    final auth = FakeAuthRepository(
      initial: const AuthSessionState.signedOut(),
    );
    addTearDown(auth.dispose);

    await pumpApp(tester, auth);
    expect(find.text('Enviarme el código'), findsOneWidget);

    auth.emit(signedIn);
    await tester.pumpAndSettle();

    expect(find.text('Movimientos'), findsWidgets);
    expect(find.text('Enviarme el código'), findsNothing);
  });

  testWidgets('al cerrar sesión el router vuelve a Entrar', (tester) async {
    final auth = FakeAuthRepository(initial: signedIn);
    addTearDown(auth.dispose);

    await pumpApp(tester, auth);
    expect(find.text('Movimientos'), findsWidgets);

    auth.emit(const AuthSessionState.signedOut());
    await tester.pumpAndSettle();

    expect(find.text('Enviarme el código'), findsOneWidget);
  });

  testWidgets('estando adentro no se puede volver a Entrar', (tester) async {
    final auth = FakeAuthRepository(initial: signedIn);
    addTearDown(auth.dispose);

    final container = await pumpApp(tester, auth);

    container.read(routerProvider).go(AppRoutes.entrar);
    await tester.pumpAndSettle();

    expect(find.text('Enviarme el código'), findsNothing);
    expect(find.text('Inicio'), findsWidgets);
  });
}
