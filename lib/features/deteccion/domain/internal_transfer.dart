import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';

part 'internal_transfer.freezed.dart';

/// Dos notificaciones que resultan ser la misma plata moviéndose entre dos
/// cuentas propias: lo que salió de una cuenta y lo que entró en la otra.
///
/// [desde] es la transferencia que salió, [hacia] la que entró y [monto] la
/// plata que se movió, en pesos.
@freezed
abstract class InternalTransfer with _$InternalTransfer {
  const factory({
    required ParsedMovement desde,
    required ParsedMovement hacia,
    required int monto,
  }) = _InternalTransfer;
}
