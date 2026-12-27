import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';

part 'parsed_movement.freezed.dart';
part 'parsed_movement.g.dart';

/// Qué clase de movimiento se alcanzó a entender en una notificación.
///
/// Es un conjunto cerrado: si el texto no se entiende, el lector devuelve
/// `null` en vez de inventar un movimiento. [desconocido] se usa cuando hay
/// monto y dirección, pero el tipo exacto no se puede deducir.
enum MovementKind {
  /// Una compra en un comercio.
  compra,

  /// Una transferencia que salió de una cuenta propia.
  transferenciaEnviada,

  /// Una transferencia que entró a una cuenta propia.
  transferenciaRecibida,

  /// Un retiro de efectivo.
  retiro,

  /// El pago de un servicio o una obligación.
  pago,

  /// Hay monto y dirección, pero no se pudo deducir el tipo.
  desconocido,
}

/// Convierte el texto que se guardaría en la base de datos a [MovementKind].
MovementKind movementKindFromJson(String value) {
  return switch (value) {
    'compra' => MovementKind.compra,
    'transferencia_enviada' => MovementKind.transferenciaEnviada,
    'transferencia_recibida' => MovementKind.transferenciaRecibida,
    'retiro' => MovementKind.retiro,
    'pago' => MovementKind.pago,
    'desconocido' => MovementKind.desconocido,
    _ => throw FormatException('Tipo de movimiento desconocido: $value'),
  };
}

/// Convierte [MovementKind] al texto que espera la base de datos.
String movementKindToJson(MovementKind kind) => switch (kind) {
  MovementKind.compra => 'compra',
  MovementKind.transferenciaEnviada => 'transferencia_enviada',
  MovementKind.transferenciaRecibida => 'transferencia_recibida',
  MovementKind.retiro => 'retiro',
  MovementKind.pago => 'pago',
  MovementKind.desconocido => 'desconocido',
};

/// Un movimiento propuesto a partir de una notificación bancaria.
///
/// Es solo una propuesta: el usuario decide si lo guarda o lo edita. Nunca
/// inventa un monto; si el texto no se entiende, el lector devuelve `null`.
///
/// [merchant] es el comercio, [counterparty] es la persona que envía o recibe,
/// [last4] son los últimos cuatro dígitos de una tarjeta o cuenta y
/// [destinationApp] es la pista de a qué app o banco va la plata cuando la
/// notificación lo menciona.
@freezed
abstract class ParsedMovement with _$ParsedMovement {
  const factory({
    @JsonKey(fromJson: movementKindFromJson, toJson: movementKindToJson)
    required MovementKind kind,
    @JsonKey(
      fromJson: movementDirectionFromJson,
      toJson: movementDirectionToJson,
    )
    required MovementDirection direction,
    required int amount,
    required String sourceApp,
    required String sourceLabel,
    required DateTime postedAt,
    required double confidence,
    required String notificationId,
    String? merchant,
    String? counterparty,
    String? last4,
    String? destinationApp,
  }) = _ParsedMovement;

  factory fromJson(Map<String, dynamic> json) => _$ParsedMovementFromJson(json);
}
