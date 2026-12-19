import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/app/theme/app_theme.dart';
import 'package:mi_plata/app/theme/theme_providers.dart';
import 'package:mi_plata/core/config/config_providers.dart';
import 'package:mi_plata/features/auth/presentation/supabase_missing_screen.dart';

/// Root widget of the app.
class MiPlataApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final seedColor = ref.watch(seedColorProvider);
    final supabaseConfigured = ref.watch(supabaseConfiguredProvider);

    // Sin Supabase configurado no hay router: se explica cómo configurarlo.
    if (!supabaseConfigured) {
      return MaterialApp(
        title: 'Mi plata',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
        darkTheme: buildAppTheme(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
        themeMode: themeMode,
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
      theme: buildAppTheme(seedColor: seedColor, brightness: Brightness.light),
      darkTheme: buildAppTheme(
        seedColor: seedColor,
        brightness: Brightness.dark,
      ),
      themeMode: themeMode,
      locale: const Locale('es', 'CO'),
      supportedLocales: const [Locale('es', 'CO')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
    );
  }
}
