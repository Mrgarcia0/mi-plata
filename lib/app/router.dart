import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/features/inicio/presentation/inicio_screen.dart';
import 'package:mi_plata/features/metas/presentation/metas_screen.dart';
import 'package:mi_plata/features/mi_app/presentation/mi_app_screen.dart';
import 'package:mi_plata/features/movimientos/presentation/movimientos_screen.dart';

/// Named routes of the app.
abstract final class AppRoutes {
  static const String inicio = '/inicio';
  static const String movimientos = '/movimientos';
  static const String metas = '/metas';
  static const String miApp = '/mi-app';
}

/// Application router.
///
/// It is exposed as a provider so a single [GoRouter] instance is reused across
/// rebuilds.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.inicio,
    routes: [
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
      bottomNavigationBar: NavigationBar(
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
    );
  }
}
