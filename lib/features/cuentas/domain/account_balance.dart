import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_balance.freezed.dart';
part 'account_balance.g.dart';

/// Saldo de una cuenta, tal como lo calcula la vista `account_balances`.
@freezed
abstract class AccountBalance with _$AccountBalance {
  const factory({
    @JsonKey(name: 'account_id') required String accountId,
    @JsonKey(name: 'user_id') required String userId,
    required String name,
    required int balance,
  }) = _AccountBalance;

  factory fromJson(Map<String, dynamic> json) => _$AccountBalanceFromJson(json);
}
