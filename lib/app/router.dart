import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/features/auth/application/auth_providers.dart';
import 'package:mi_plata/features/auth/presentation/codigo_screen.dart';
import 'package:mi_plata/features/auth/presentation/entrar_screen.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/cuentas/presentation/cuenta_form_screen.dart';
import 'package:mi_plata/features/cuentas/presentation/cuentas_screen.dart';
import 'package:mi_plata/features/deteccion/presentation/capturadas_screen.dart';
import 'package:mi_plata/features/deteccion/presentation/deteccion_screen.dart';
import 'package:mi_plata/features/deteccion/presentation/privacidad_screen.dart';
import 'package:mi_plata/features/inicio/presentation/inicio_screen.dart';
import 'package:mi_plata/features/metas/presentation/metas_screen.dart';
import 'package:mi_plata/features/mi_app/presentation/mi_app_screen.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/anotar_args.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar_screen.dart';
import 'package:mi_plata/features/movimientos/presentation/confirmar/confirmar_screen.dart';
import 'package:mi_plata/features/movimientos/presentation/movimientos_screen.dart';

/// Named routes of the app.
abstract final class AppRoutes {
  /// Ingreso del correo.
  static const String entrar = '/entrar';

  /// Ingreso del código de 6 dígitos.
  static const String codigo = '/codigo';

  /// Pestaña de resumen.
  static const String inicio = '/inicio';

  /// Pestaña de movimientos.
  static const String movimientos = '/movimientos';

  /// Pestaña de metas.
  static const String metas = '/metas';

  /// Pestaña de ajustes.
  static const String miApp = '/mi-app';

  /// Lista de cuentas.
  static const String cuentas = '/cuentas';

  /// Formulario para crear una cuenta.
  static const String cuentaNueva = '/cuentas/nueva';

  /// Formulario para editar una cuenta (recibe la cuenta en `extra`).
  static const String cuentaEditar = '/cuentas/editar';

  /// Registro rápido (recibe un movimiento en `extra` para editarlo).
  static const String anotar = '/anotar';

  /// Confirmación de los movimientos detectados (recibe el id de inicio en
  /// `extra`).
  static const String confirmar = '/confirmar';

  /// Detección automática de gastos e ingresos (beta).
  static const String deteccion = '/deteccion';

  /// Aviso de privacidad de la detección automática.
  static const String deteccionPrivacidad = '/deteccion/privacidad';

  /// Notificaciones capturadas (para revisar ejemplos reales).
  static const String deteccionCapturadas = '/deteccion/capturadas';

  /// Rutas a las que se entra sin sesión.
  static const Set<String> sinSesion = {entrar, codigo};
}

/// Application router.
///
/// It is exposed as a provider so a single [GoRouter] instance is reused across
/// rebuilds.
final routerProvider = Provider<GoRouter>((ref) {
  // Se refresca el router cada vez que cambia la sesión.
  final refresh = ValueNotifier<int>(0);
  ref
    ..onDispose(refresh.dispose)
    ..listen(sessionProvider, (_, _) => refresh.value += 1);

  return GoRouter(
    initialLocation: AppRoutes.inicio,
    refreshListenable: refresh,
    redirect: (context, state) {
      final isSignedIn = ref.read(sessionProvider).isSignedIn;
      final goingToAuth = AppRoutes.sinSesion.contains(state.matchedLocation);

      // Sin sesión solo se puede estar en "Entrar" o en "Código".
      if (!isSignedIn && !goingToAuth) {
        return AppRoutes.entrar;
      }
      // Con sesión no se puede volver a "Entrar" ni a "Código".
      if (isSignedIn && goingToAuth) {
        return AppRoutes.inicio;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.entrar,
        builder: (context, state) => const EntrarScreen(),
      ),
      GoRoute(
        path: AppRoutes.codigo,
        builder: (context, state) {
          final email = state.extra;
          return email is String
              ? CodigoScreen(email: email)
              : const EntrarScreen();
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.inicio,
                builder: (context, state) => const InicioScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.movimientos,
                builder: (context, state) => const MovimientosScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.metas,
                builder: (context, state) => const MetasScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.miApp,
                builder: (context, state) => const MiAppScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.cuentas,
        builder: (context, state) => const CuentasScreen(),
      ),
      GoRoute(
        path: AppRoutes.cuentaNueva,
        builder: (context, state) => const CuentaFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.cuentaEditar,
        builder: (context, state) {
          final account = state.extra;
          return account is Account
              ? CuentaFormScreen(account: account)
              : const CuentaFormScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.anotar,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is AnotarArgs) {
            return AnotarScreen(
              transaction: extra.transaction,
              confirmOnSave: extra.confirmOnSave,
            );
          }
          return AnotarScreen(transaction: extra is Transaction ? extra : null);
        },
      ),
      GoRoute(
        path: AppRoutes.confirmar,
        builder: (context, state) {
          final startId = state.extra;
          return ConfirmarScreen(startId: startId is String ? startId : null);
        },
      ),
      GoRoute(
        path: AppRoutes.deteccion,
        builder: (context, state) => const DeteccionScreen(),
      ),
      GoRoute(
        path: AppRoutes.deteccionPrivacidad,
        builder: (context, state) => const PrivacidadScreen(),
      ),
      GoRoute(
        path: AppRoutes.deteccionCapturadas,
        builder: (context, state) => const CapturadasScreen(),
      ),
    ],
  );
});

/// Shell that holds the bottom navigation bar with the 4 tabs.
///
/// [StatefulShellRoute] keeps the state of every tab alive while switching.
class HomeShell extends StatelessWidget {
  const new({required this.navigationShell, super.key});

  /// Shell state provided by go_router.
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: context.tokens.colors.card,
          border: Border(top: BorderSide(color: context.tokens.colors.border)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: navigationShell.goBranch,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.swap_horiz_outlined),
              selectedIcon: Icon(Icons.swap_horiz),
              label: 'Movimientos',
            ),
            NavigationDestination(
              icon: Icon(Icons.flag_outlined),
              selectedIcon: Icon(Icons.flag),
              label: 'Metas',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Mi app',
            ),
          ],
        ),
      ),
    );
  }
}
