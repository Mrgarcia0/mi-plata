// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Account _$AccountFromJson(Map<String, dynamic> json) => _Account(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  name: json['name'] as String,
  kind: $enumDecode(_$AccountKindEnumMap, json['kind']),
  institution: json['institution'] as String?,
  last4: json['last4'] as String?,
  openingBalance: (json['opening_balance'] as num?)?.toInt() ?? 0,
  archived: json['archived'] as bool? ?? false,
  notificationPackage: json['notification_package'] as String?,
);

Map<String, dynamic> _$AccountToJson(_Account instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'name': instance.name,
  'kind': _$AccountKindEnumMap[instance.kind]!,
  'institution': instance.institution,
  'last4': instance.last4,
  'opening_balance': instance.openingBalance,
  'archived': instance.archived,
  'notification_package': instance.notificationPackage,
};

const _$AccountKindEnumMap = {
  AccountKind.efectivo: 'efectivo',
  AccountKind.ahorros: 'ahorros',
  AccountKind.corriente: 'corriente',
  AccountKind.tarjetaCredito: 'tarjeta_credito',
  AccountKind.billetera: 'billetera',
  AccountKind.otro: 'otro',
};
