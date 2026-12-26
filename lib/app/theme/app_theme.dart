import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_accent.dart';
import 'package:mi_plata/app/theme/app_colors.dart';
import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';

/// Nombre visible de la app.
const String appName = 'Mi plata';

/// Inicial que se muestra en el cuadro de la app.
const String appInitial = 'M';

/// Familia tipográfica de la app: Inter (asset local, licencia OFL).
const String appFontFamily = 'Inter';

/// Color del texto y los íconos que van encima del color principal.
const Color _onAccent = Color(0xFFFFFFFF);

/// Construye el [ThemeData] de Material 3 a partir de los tokens del estilo
/// "A · Cálido".
///
/// [accent] es el color principal que eligió el usuario y [brightness] el modo.
ThemeData buildAppTheme({
  required Color accent,
  required Brightness brightness,
}) {
  final colors = AppColors.forBrightness(brightness);
  final tint = accentTint(accent, brightness: brightness);
  final accentOnCard = accentOnSurface(
    accent,
    brightness: brightness,
    background: colors.card,
  );
  final scheme = _colorScheme(accent: accent, tint: tint, colors: colors);
  final textTheme = _textTheme(colors);
  final tokens = AppTokens.from(brightness: brightness, accent: accent);

  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: appFontFamily,
    textTheme: textTheme,
    scaffoldBackgroundColor: colors.background,
    canvasColor: colors.background,
    dividerColor: colors.divider,
    extensions: [tokens],
    appBarTheme: AppBarThemeData(
      backgroundColor: colors.background,
      foregroundColor: colors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: IconThemeData(color: colors.textPrimary),
      actionsIconTheme: IconThemeData(color: colors.textPrimary),
    ),
    cardTheme: CardThemeData(
      color: colors.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: colors.border),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: colors.divider,
      thickness: 1,
      space: 1,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screen,
        vertical: 4,
      ),
      minTileHeight: AppSizes.tapTarget,
      tileColor: Colors.transparent,
      iconColor: colors.textSecondary,
      textColor: colors.textPrimary,
      titleTextStyle: textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w500,
      ),
      subtitleTextStyle: textTheme.bodySmall,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: colors.card,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: appFontFamily,
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? accentOnCard : colors.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 24,
          color: selected ? accentOnCard : colors.textSecondary,
        );
      }),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.card,
      selectedColor: tint,
      secondarySelectedColor: tint,
      brightness: brightness,
      elevation: 0,
      pressElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      showCheckmark: false,
      checkmarkColor: accent,
      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: colors.textPrimary,
      ),
      secondaryLabelStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      shape: StadiumBorder(side: BorderSide(color: colors.controlBorder)),
      side: BorderSide(color: colors.controlBorder),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.card
              : colors.segmentTrack,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.textPrimary
              : colors.textSecondary,
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: appFontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        side: const WidgetStatePropertyAll(BorderSide.none),
        elevation: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? 1 : 0,
        ),
        shadowColor: WidgetStatePropertyAll(colors.border),
        minimumSize: const WidgetStatePropertyAll(Size(0, AppSizes.tapTarget)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.segment),
          ),
        ),
      ),
      selectedIcon: const SizedBox.shrink(),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.background,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 14,
      ),
      labelStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 15,
        color: colors.textSecondary,
      ),
      floatingLabelStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 13,
        color: colors.textSecondary,
      ),
      hintStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 15,
        color: colors.textSecondary,
      ),
      errorStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 13,
        color: scheme.error,
      ),
      counterStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 12,
        color: colors.textSecondary,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: colors.controlBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: colors.controlBorder),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: colors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: accent, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(88, AppSizes.button),
        backgroundColor: accent,
        foregroundColor: _onAccent,
        disabledBackgroundColor: colors.controlBorder,
        disabledForegroundColor: colors.textSecondary,
        textStyle: const TextStyle(
          fontFamily: appFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(88, AppSizes.button),
        foregroundColor: colors.textPrimary,
        side: BorderSide(color: colors.controlBorder),
        textStyle: const TextStyle(
          fontFamily: appFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accentOnCard,
        minimumSize: const Size(AppSizes.tapTarget, AppSizes.tapTarget),
        textStyle: const TextStyle(
          fontFamily: appFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: colors.textPrimary,
        minimumSize: const Size(AppSizes.tapTarget, AppSizes.tapTarget),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: accent,
      foregroundColor: _onAccent,
      elevation: 3,
      focusElevation: 3,
      hoverElevation: 3,
      highlightElevation: 4,
      shape: const StadiumBorder(),
      extendedSizeConstraints: const BoxConstraints.tightFor(
        height: AppSizes.fab,
      ),
      extendedTextStyle: const TextStyle(
        fontFamily: appFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: colors.border),
      ),
      titleTextStyle: textTheme.titleMedium,
      contentTextStyle: textTheme.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.card,
      contentTextStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 15,
        color: colors.textPrimary,
      ),
      actionTextColor: accentOnCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
        side: BorderSide(color: colors.border),
      ),
    ),
  );
}

ColorScheme _colorScheme({
  required Color accent,
  required Color tint,
  required AppColors colors,
}) {
  final base = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: colors.brightness,
  );
  final error = colors.isDark
      ? const Color(0xFFF2B8B5)
      : const Color(0xFFB3261E);
  final onError = colors.isDark
      ? const Color(0xFF601410)
      : const Color(0xFFFFFFFF);
  final errorContainer = colors.isDark
      ? const Color(0xFF8C1D18)
      : const Color(0xFFF9DEDC);
  final onErrorContainer = colors.isDark
      ? const Color(0xFFF9DEDC)
      : const Color(0xFF410E0B);

  return base.copyWith(
    primary: accent,
    onPrimary: _onAccent,
    primaryContainer: tint,
    onPrimaryContainer: colors.textPrimary,
    surface: colors.background,
    onSurface: colors.textPrimary,
    onSurfaceVariant: colors.textSecondary,
    surfaceContainerLowest: colors.background,
    surfaceContainerLow: colors.background,
    surfaceContainer: colors.background,
    surfaceContainerHigh: colors.card,
    surfaceContainerHighest: colors.card,
    outline: colors.controlBorder,
    outlineVariant: colors.border,
    error: error,
    onError: onError,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
  );
}

TextTheme _textTheme(AppColors colors) {
  final typography = Typography.material2021();
  final geometry = colors.isDark ? typography.white : typography.black;
  return geometry
      .apply(
        fontFamily: appFontFamily,
        bodyColor: colors.textPrimary,
        displayColor: colors.textPrimary,
      )
      .copyWith(
        displaySmall: TextStyle(
          fontFamily: appFontFamily,
          fontSize: 44,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.88,
          height: 1.1,
          color: colors.textPrimary,
        ),
        headlineSmall: TextStyle(
          fontFamily: appFontFamily,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 1.2,
          color: colors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: appFontFamily,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 1.2,
          color: colors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: appFontFamily,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          height: 1.25,
          color: colors.textPrimary,
        ),
        titleSmall: TextStyle(
          fontFamily: appFontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: colors.textSecondary,
        ),
        bodyLarge: TextStyle(
          fontFamily: appFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.35,
          color: colors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: appFontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w400,
          height: 1.35,
          color: colors.textPrimary,
        ),
        bodySmall: TextStyle(
          fontFamily: appFontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          height: 1.35,
          color: colors.textSecondary,
        ),
        labelLarge: TextStyle(
          fontFamily: appFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.2,
          color: colors.textPrimary,
        ),
        labelMedium: TextStyle(
          fontFamily: appFontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          height: 1.2,
          color: colors.textSecondary,
        ),
      );
}
