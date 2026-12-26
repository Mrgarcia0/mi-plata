/// Hacia dónde va la plata.
///
/// Es el mismo conjunto de valores que usa la base de datos para el `kind` de
/// una categoría y el `direction` de un movimiento.
enum MovementDirection {
  /// Sale plata (un gasto).
  gasto,

  /// Entra plata (un ingreso).
  ingreso,
}

/// Convierte el texto guardado en la base de datos a [MovementDirection].
MovementDirection movementDirectionFromJson(String value) {
  return switch (value) {
    'gasto' => MovementDirection.gasto,
    'ingreso' => MovementDirection.ingreso,
    _ => throw FormatException('Dirección desconocida: $value'),
  };
}

/// Convierte [MovementDirection] al texto que espera la base de datos.
String movementDirectionToJson(MovementDirection direction) => direction.name;

/// Nombre para mostrar en pantalla.
extension MovementDirectionLabel on MovementDirection {
  /// Texto en español de la dirección.
  String get label => switch (this) {
    MovementDirection.gasto => 'Gasto',
    MovementDirection.ingreso => 'Ingreso',
  };
}
