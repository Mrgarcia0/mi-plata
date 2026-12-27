import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/app/theme/app_theme.dart';
import 'package:mi_plata/app/theme/theme_providers.dart';
import 'package:mi_plata/core/config/config_providers.dart';
import 'package:mi_plata/features/auth/presentation/supabase_missing_screen.dart';
import 'package:mi_plata/features/deteccion/application/detection_providers.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';

/// Root widget of the app.
class MiPlataApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<MiPlataApp> createState() => _MiPlataAppState();
}

class _MiPlataAppState extends ConsumerState<MiPlataApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(appThemeProvider);
    final supabaseConfigured = ref.watch(supabaseConfiguredProvider);

    // Al volver al primer plano, si la detección encontró movimientos nuevos,
    // se avisa con un "Detectamos N movimientos".
    ref.listen(newDetectionsCountProvider, (_, count) {
      if (count > 0) {
        _showDetectedSnackBar(count);
      }
    });

    // Sin Supabase configurado no hay router: se explica cómo configurarlo.
    if (!supabaseConfigured) {
      return MaterialApp(
        title: 'Mi plata',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: _messengerKey,
        theme: buildAppTheme(
          accent: theme.accent,
          brightness: Brightness.light,
        ),
        darkTheme: buildAppTheme(
          accent: theme.accent,
          brightness: Brightness.dark,
        ),
        themeMode: theme.themeMode,
        locale: const Locale('es', 'CO'),
        supportedLocales: const [Locale('es', 'CO')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const SupabaseMissingScreen(),
      );
    }

    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Mi plata',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: buildAppTheme(accent: theme.accent, brightness: Brightness.light),
      darkTheme: buildAppTheme(
        accent: theme.accent,
        brightness: Brightness.dark,
      ),
      themeMode: theme.themeMode,
      locale: const Locale('es', 'CO'),
      supportedLocales: const [Locale('es', 'CO')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
    );
  }

  /// Muestra el aviso de movimientos detectados y lo marca como visto.
  void _showDetectedSnackBar(int count) {
    final messenger = _messengerKey.currentState;
    if (messenger == null) {
      return;
    }
    final noun = count == 1 ? 'movimiento' : 'movimientos';
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Detectamos $count $noun'),
          action: SnackBarAction(
            label: 'Revisar',
            onPressed: () => unawaited(_openConfirmar()),
          ),
        ),
      );
    ref.read(newDetectionsCountProvider.notifier).clear();
  }

  /// Abre Confirmar solo cuando los pendientes ya se cargaron, para que la
  /// pantalla no arranque con la lista vacía mientras la consulta va en camino.
  Future<void> _openConfirmar() async {
    try {
      await ref.read(pendingTransactionsProvider.future);
    } on Object catch (error) {
      // Si la carga falla, igual se abre: la pantalla muestra el error.
      debugPrint('No se pudieron cargar los pendientes: $error');
    }
    if (!mounted) {
      return;
    }
    unawaited(ref.read(routerProvider).push(AppRoutes.confirmar));
  }
}
