import 'package:material_ui/material_ui.dart';

/// Default primary color of the app.
const Color defaultSeedColor = Color(0xFFC2410C);

/// Builds the app [ThemeData] from a seed color.
///
/// Material 3 is the default in this Flutter version, so `useMaterial3` is not
/// passed on purpose.
ThemeData buildAppTheme({
  required Color seedColor,
  required Brightness brightness,
}) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    ),
  );
}
