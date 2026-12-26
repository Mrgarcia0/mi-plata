/// Espaciados del sistema de diseño.
abstract final class AppSpacing {
  /// Margen lateral de las pantallas.
  static const double screen = 20;

  /// Espacio pequeño.
  static const double sm = 8;

  /// Espacio mediano.
  static const double md = 16;

  /// Espacio grande.
  static const double lg = 24;
}

/// Radios del sistema de diseño.
abstract final class AppRadius {
  /// Tarjetas.
  static const double card = 16;

  /// Botones.
  static const double button = 14;

  /// Campos de texto.
  static const double field = 12;

  /// Selector segmentado.
  static const double segment = 12;

  /// Cuadro con la inicial de la app.
  static const double badge = 10;

  /// Secciones de "Mi app".
  static const double section = 18;

  /// Fichas en forma de píldora (radio completo).
  static const double pill = 999;
}

/// Alturas y tamaños del sistema de diseño.
abstract final class AppSizes {
  /// Alto del botón principal.
  static const double button = 54;

  /// Tamaño mínimo de cualquier cosa tocable.
  static const double tapTarget = 44;

  /// Alto del botón flotante "Anotar".
  static const double fab = 56;

  /// Alto de las fichas de categoría y cuenta.
  static const double chip = 40;

  /// Alto de las teclas del teclado numérico.
  static const double key = 56;
}
