import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mi_plata/app/theme/app_accent.dart';
import 'package:mi_plata/app/theme/theme_preferences.dart';
import 'package:mi_plata/app/theme/theme_repository.dart';
import 'package:mi_plata/core/config/config_providers.dart';
import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/features/auth/application/auth_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Dónde se guardan las preferencias de tema en el teléfono.
///
/// Se sobreescribe en `main()` con la implementación de `shared_preferences`.
final themePreferencesStorageProvider = Provider<ThemePreferencesStorage>(
  (ref) => throw UnimplementedError(
    'Falta inyectar el almacenamiento local del tema.',
  ),
);

/// De dónde se leen y guardan las preferencias de tema en Supabase.
///
/// En las pruebas se sobreescribe con un doble.
final themePreferencesRepositoryProvider = Provider<ThemePreferencesRepository>(
  (ref) => SupabaseThemePreferencesRepository(
    SupabaseClientGateway(Supabase.instance.client),
  ),
);

/// El estado del tema: color principal y modo.
@immutable
class AppThemeState {
  const new({required this.accentHex, required this.themeMode});

  /// Hex del color principal elegido.
  final String accentHex;

  /// Modo de tema elegido.
  final ThemeMode themeMode;

  /// El color principal ya resuelto contra la paleta.
  Color get accent => accentFromHex(accentHex).color;

  /// Una copia con los campos que se pasen cambiados.
  AppThemeState copyWith({String? accentHex, ThemeMode? themeMode}) {
    return AppThemeState(
      accentHex: accentHex ?? this.accentHex,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AppThemeState &&
        other.accentHex == accentHex &&
        other.themeMode == themeMode;
  }

  @override
  int get hashCode => Object.hash(accentHex, themeMode);
}

/// Controla el color principal y el modo de tema.
///
/// Arranca con lo que hay guardado en el teléfono (sin parpadeo) y luego
/// sincroniza con Supabase.
class AppThemeController extends Notifier<AppThemeState> {
  @override
  AppThemeState build() {
    // Al iniciar sesión se traen las preferencias del servidor.
    ref.listen(sessionProvider, (_, next) {
      if (next.isSignedIn) {
        unawaited(_pullFromRemote());
      }
    }, fireImmediately: true);

    final storage = ref.watch(themePreferencesStorageProvider);
    return AppThemeState(
      accentHex: storage.readAccentHex() ?? defaultAccentHex,
      themeMode: themeModeFromCode(storage.readThemeModeCode()),
    );
  }

  /// Modo de tema actual.
  ThemeMode get themeMode => state.themeMode;

  /// Hex del color principal actual.
  String get accentHex => state.accentHex;

  /// Cambia el modo de tema y lo guarda.
  void setThemeMode(ThemeMode mode) => _apply(state.copyWith(themeMode: mode));

  /// Cambia el color principal y lo guarda.
  void setAccentHex(String hex) => _apply(state.copyWith(accentHex: hex));

  void _apply(AppThemeState next) {
    state = next;
    final preferences = ThemePreferences(
      accentHex: next.accentHex,
      themeMode: next.themeMode,
    );
    final storage = ref.read(themePreferencesStorageProvider);
    unawaited(storage.writeAccentHex(preferences.accentHex));
    unawaited(
      storage.writeThemeModeCode(themeModeToCode(preferences.themeMode)),
    );
    unawaited(_pushToRemote(preferences));
  }

  Future<void> _pullFromRemote() async {
    final userId = ref.read(sessionProvider).userId;
    if (userId == null || !ref.read(supabaseConfiguredProvider)) {
      return;
    }
    try {
      final remote = await ref.read(themePreferencesRepositoryProvider).fetch();
      state = AppThemeState(
        accentHex: remote.accentHex,
        themeMode: remote.themeMode,
      );
      final storage = ref.read(themePreferencesStorageProvider);
      unawaited(storage.writeAccentHex(remote.accentHex));
      unawaited(storage.writeThemeModeCode(themeModeToCode(remote.themeMode)));
    } on Object {
      // Si no se puede leer del servidor, se queda lo que ya había local.
    }
  }

  Future<void> _pushToRemote(ThemePreferences preferences) async {
    final userId = ref.read(sessionProvider).userId;
    if (userId == null || !ref.read(supabaseConfiguredProvider)) {
      return;
    }
    try {
      await ref
          .read(themePreferencesRepositoryProvider)
          .save(userId: userId, preferences: preferences);
    } on Object {
      // Lo local ya quedó guardado: perder la sincronización no es crítico.
    }
  }
}

/// El estado del tema de la app.
final appThemeProvider = NotifierProvider<AppThemeController, AppThemeState>(
  AppThemeController.new,
);
