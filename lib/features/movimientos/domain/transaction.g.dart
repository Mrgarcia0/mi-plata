// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Transaction _$TransactionFromJson(Map<String, dynamic> json) => _Transaction(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  accountId: json['account_id'] as String,
  amount: (json['amount'] as num).toInt(),
  direction: movementDirectionFromJson(json['direction'] as String),
  occurredAt: DateTime.parse(json['occurred_at'] as String),
  categoryId: json['category_id'] as String?,
  merchant: json['merchant'] as String?,
  note: json['note'] as String?,
  source:
      $enumDecodeNullable(_$TransactionSourceEnumMap, json['source']) ??
      TransactionSource.manual,
  status:
      $enumDecodeNullable(_$TransactionStatusEnumMap, json['status']) ??
      TransactionStatus.confirmado,
  externalRef: json['external_ref'] as String?,
  transferGroupId: json['transfer_group_id'] as String?,
  cardLast4: json['card_last4'] as String?,
);

Map<String, dynamic> _$TransactionToJson(_Transaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'account_id': instance.accountId,
      'amount': instance.amount,
      'direction': movementDirectionToJson(instance.direction),
      'occurred_at': instance.occurredAt.toIso8601String(),
      'category_id': instance.categoryId,
      'merchant': instance.merchant,
      'note': instance.note,
      'source': _$TransactionSourceEnumMap[instance.source]!,
      'status': _$TransactionStatusEnumMap[instance.status]!,
      'external_ref': instance.externalRef,
      'transfer_group_id': instance.transferGroupId,
      'card_last4': instance.cardLast4,
    };

const _$TransactionSourceEnumMap = {
  TransactionSource.manual: 'manual',
  TransactionSource.notificacion: 'notificacion',
};

const _$TransactionStatusEnumMap = {
  TransactionStatus.pendiente: 'pendiente',
  TransactionStatus.confirmado: 'confirmado',
  TransactionStatus.descartado: 'descartado',
};
