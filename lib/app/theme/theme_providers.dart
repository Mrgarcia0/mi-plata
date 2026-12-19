import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_theme.dart';

/// Seed color of the theme.
///
/// It is fixed for now; when the color becomes user configurable this turns
/// into another notifier.
final seedColorProvider = Provider<Color>((ref) => defaultSeedColor);

/// Controls the theme mode (light, dark or automatic).
///
/// The state lives in memory: restarting the app resets it to
/// [ThemeMode.system].
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Changes the theme mode live.
  set mode(ThemeMode mode) => state = mode;

  /// Current theme mode.
  ThemeMode get mode => state;
}

/// Current theme mode.
final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
