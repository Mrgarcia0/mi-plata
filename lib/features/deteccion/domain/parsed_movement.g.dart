// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parsed_movement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ParsedMovement _$ParsedMovementFromJson(Map<String, dynamic> json) =>
    _ParsedMovement(
      kind: movementKindFromJson(json['kind'] as String),
      direction: movementDirectionFromJson(json['direction'] as String),
      amount: (json['amount'] as num).toInt(),
      sourceApp: json['sourceApp'] as String,
      sourceLabel: json['sourceLabel'] as String,
      postedAt: DateTime.parse(json['postedAt'] as String),
      confidence: (json['confidence'] as num).toDouble(),
      notificationId: json['notificationId'] as String,
      merchant: json['merchant'] as String?,
      counterparty: json['counterparty'] as String?,
      last4: json['last4'] as String?,
      destinationApp: json['destinationApp'] as String?,
    );

Map<String, dynamic> _$ParsedMovementToJson(_ParsedMovement instance) =>
    <String, dynamic>{
      'kind': movementKindToJson(instance.kind),
      'direction': movementDirectionToJson(instance.direction),
      'amount': instance.amount,
      'sourceApp': instance.sourceApp,
      'sourceLabel': instance.sourceLabel,
      'postedAt': instance.postedAt.toIso8601String(),
      'confidence': instance.confidence,
      'notificationId': instance.notificationId,
      'merchant': instance.merchant,
      'counterparty': instance.counterparty,
      'last4': instance.last4,
      'destinationApp': instance.destinationApp,
    };
