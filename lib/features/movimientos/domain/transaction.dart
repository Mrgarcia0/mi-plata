import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mi_plata/core/domain/movement_direction.dart';

part 'transaction.freezed.dart';
part 'transaction.g.dart';

/// De dónde salió el movimiento.
@JsonEnum()
enum TransactionSource {
  /// Lo anotó la persona a mano.
  @JsonValue('manual')
  manual,

  /// Lo detectó la app desde una notificación.
  @JsonValue('notificacion')
  notificacion,
}

/// En qué estado está el movimiento.
@JsonEnum()
enum TransactionStatus {
  /// Falta confirmarlo.
  @JsonValue('pendiente')
  pendiente,

  /// Ya cuenta para los saldos.
  @JsonValue('confirmado')
  confirmado,

  /// Se descartó.
  @JsonValue('descartado')
  descartado,
}

/// Un movimiento de plata (gasto o ingreso).
@freezed
abstract class Transaction with _$Transaction {
  const factory({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'account_id') required String accountId,
    required int amount,
    @JsonKey(
      name: 'direction',
      fromJson: movementDirectionFromJson,
      toJson: movementDirectionToJson,
    )
    required MovementDirection direction,
    @JsonKey(name: 'occurred_at') required DateTime occurredAt,
    @JsonKey(name: 'category_id') String? categoryId,
    String? merchant,
    String? note,
    @Default(TransactionSource.manual) TransactionSource source,
    @Default(TransactionStatus.confirmado) TransactionStatus status,
    @JsonKey(name: 'external_ref') String? externalRef,
    @JsonKey(name: 'transfer_group_id') String? transferGroupId,
    @JsonKey(name: 'card_last4') String? cardLast4,
  }) = _Transaction;

  factory fromJson(Map<String, dynamic> json) => _$TransactionFromJson(json);
}
