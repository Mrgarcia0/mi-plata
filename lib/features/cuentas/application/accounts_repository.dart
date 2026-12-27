import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/cuentas/domain/account_balance.dart';
import 'package:mi_plata/features/cuentas/domain/account_matching.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';

/// Acceso a las cuentas del usuario.
///
/// Se abstrae para poder simularlo en las pruebas sin llamar a Supabase.
abstract interface class AccountsRepository {
  /// Las cuentas del usuario que no se han borrado.
  Future<List<Account>> fetchAccounts();

  /// Los saldos que calcula la vista `account_balances`.
  Future<List<AccountBalance>> fetchBalances();

  /// Crea una cuenta y devuelve la fila guardada.
  Future<Account> createAccount({
    required String name,
    required AccountKind kind,
    required int openingBalance,
    String? institution,
    String? last4,
  });

  /// Actualiza una cuenta existente.
  Future<Account> updateAccount({
    required String id,
    required String name,
    required AccountKind kind,
    required int openingBalance,
    String? institution,
    String? last4,
  });

  /// Archiva una cuenta: deja de aparecer al anotar, pero sus movimientos se
  /// conservan. No borra nada.
  Future<void> archiveAccount(String id);

  /// Fija (o quita, con `null`) la app cuyas notificaciones alimentan esta
  /// cuenta.
  Future<void> setNotificationPackage(String accountId, String? packageName);

  /// La cuenta que corresponde a un movimiento detectado, o `null` si ninguna
  /// (queda "sin cuenta asignada").
  Future<Account?> findAccountForMovement(ParsedMovement movement);
}

/// Implementación real sobre Supabase.
class SupabaseAccountsRepository implements AccountsRepository {
  new(this._gateway);

  final SupabaseGateway _gateway;

  static const String _table = 'accounts';
  static const String _balancesView = 'account_balances';

  @override
  Future<List<Account>> fetchAccounts() async {
    try {
      final rows = await _gateway.select(
        _table,
        onlyNotDeleted: true,
        orderBy: 'created_at',
        ascending: true,
      );
      return rows.map(Account.fromJson).toList();
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<List<AccountBalance>> fetchBalances() async {
    try {
      final rows = await _gateway.select(
        _balancesView,
        orderBy: 'name',
        ascending: true,
      );
      return rows.map(AccountBalance.fromJson).toList();
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<Account> createAccount({
    required String name,
    required AccountKind kind,
    required int openingBalance,
    String? institution,
    String? last4,
  }) async {
    try {
      final row = await _gateway.insertSingle(_table, {
        'name': name,
        'kind': kind.dbValue,
        'institution': institution,
        'last4': last4,
        'opening_balance': openingBalance,
      });
      return Account.fromJson(row);
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<Account> updateAccount({
    required String id,
    required String name,
    required AccountKind kind,
    required int openingBalance,
    String? institution,
    String? last4,
  }) async {
    try {
      final row = await _gateway.updateSingle(_table, id, {
        'name': name,
        'kind': kind.dbValue,
        'institution': institution,
        'last4': last4,
        'opening_balance': openingBalance,
      });
      return Account.fromJson(row);
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<void> archiveAccount(String id) async {
    try {
      await _gateway.updateById(_table, id, {'archived': true});
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<void> setNotificationPackage(
    String accountId,
    String? packageName,
  ) async {
    try {
      await _gateway.updateById(_table, accountId, {
        'notification_package': packageName,
      });
    } on Object catch (error) {
      throw describeDataError(error);
    }
  }

  @override
  Future<Account?> findAccountForMovement(ParsedMovement movement) async {
    final accounts = await fetchAccounts();
    return accountForMovement(accounts, movement);
  }
}
