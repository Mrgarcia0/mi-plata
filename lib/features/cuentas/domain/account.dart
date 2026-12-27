import 'package:freezed_annotation/freezed_annotation.dart';

part 'account.freezed.dart';
part 'account.g.dart';

/// Tipo de cuenta.
///
/// [dbValue] es exactamente el texto que guarda la base de datos.
@JsonEnum(valueField: 'dbValue')
enum AccountKind {
  /// Plata en efectivo.
  efectivo('efectivo'),

  /// Cuenta de ahorros.
  ahorros('ahorros'),

  /// Cuenta corriente.
  corriente('corriente'),

  /// Tarjeta de crédito.
  tarjetaCredito('tarjeta_credito'),

  /// Billetera virtual.
  billetera('billetera'),

  /// Otro tipo de cuenta.
  otro('otro');

  new(this.dbValue);

  /// Texto que espera y devuelve la base de datos.
  final String dbValue;

  /// Nombre para mostrar en pantalla.
  String get label => switch (this) {
    AccountKind.efectivo => 'Efectivo',
    AccountKind.ahorros => 'Ahorros',
    AccountKind.corriente => 'Corriente',
    AccountKind.tarjetaCredito => 'Tarjeta de crédito',
    AccountKind.billetera => 'Billetera',
    AccountKind.otro => 'Otro',
  };
}

/// Una cuenta del usuario (dónde está su plata).
@freezed
abstract class Account with _$Account {
  const factory({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String name,
    required AccountKind kind,
    String? institution,
    String? last4,
    @JsonKey(name: 'opening_balance') @Default(0) int openingBalance,
    @Default(false) bool archived,
    @JsonKey(name: 'notification_package') String? notificationPackage,
  }) = _Account;

  factory fromJson(Map<String, dynamic> json) => _$AccountFromJson(json);
}
