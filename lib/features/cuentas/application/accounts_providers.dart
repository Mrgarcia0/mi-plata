import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/features/cuentas/application/accounts_repository.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/cuentas/domain/account_balance.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repositorio de cuentas. En las pruebas se sobreescribe con uno falso.
final accountsRepositoryProvider = Provider<AccountsRepository>(
  (ref) => SupabaseAccountsRepository(
    SupabaseClientGateway(Supabase.instance.client),
  ),
);

/// Lista y modifica las cuentas del usuario.
class AccountsController extends AsyncNotifier<List<Account>> {
  @override
  Future<List<Account>> build() =>
      ref.watch(accountsRepositoryProvider).fetchAccounts();

  /// Crea una cuenta y refresca las listas y los saldos.
  Future<void> create({
    required String name,
    required AccountKind kind,
    required int openingBalance,
    String? institution,
    String? last4,
  }) async {
    await ref
        .read(accountsRepositoryProvider)
        .createAccount(
          name: name,
          kind: kind,
          institution: institution,
          last4: last4,
          openingBalance: openingBalance,
        );
    _refresh();
  }

  /// Edita una cuenta y refresca las listas y los saldos.
  Future<void> updateAccount({
    required String id,
    required String name,
    required AccountKind kind,
    required int openingBalance,
    String? institution,
    String? last4,
  }) async {
    await ref
        .read(accountsRepositoryProvider)
        .updateAccount(
          id: id,
          name: name,
          kind: kind,
          institution: institution,
          last4: last4,
          openingBalance: openingBalance,
        );
    _refresh();
  }

  /// Archiva una cuenta (sus movimientos se conservan).
  Future<void> archive(String id) async {
    await ref.read(accountsRepositoryProvider).archiveAccount(id);
    _refresh();
  }

  /// Fija (o quita, con `null`) la app cuyas notificaciones alimentan la
  /// cuenta [id].
  Future<void> setNotificationPackage(String id, String? packageName) async {
    await ref
        .read(accountsRepositoryProvider)
        .setNotificationPackage(id, packageName);
    _refresh();
  }

  void _refresh() {
    ref
      ..invalidateSelf()
      ..invalidate(accountBalancesProvider);
  }
}

/// Las cuentas del usuario.
final accountsProvider =
    AsyncNotifierProvider<AccountsController, List<Account>>(
      AccountsController.new,
    );

/// Saldos de las cuentas, calculados por la vista `account_balances`.
class AccountBalancesController extends AsyncNotifier<List<AccountBalance>> {
  @override
  Future<List<AccountBalance>> build() =>
      ref.watch(accountsRepositoryProvider).fetchBalances();
}

/// Los saldos de las cuentas.
final accountBalancesProvider =
    AsyncNotifierProvider<AccountBalancesController, List<AccountBalance>>(
      AccountBalancesController.new,
    );

/// Las cuentas que no están archivadas.
final activeAccountsProvider = Provider<List<Account>>((ref) {
  final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
  return accounts.where((account) => !account.archived).toList();
});

/// El saldo de cada cuenta, por su id.
final balanceByAccountProvider = Provider<Map<String, int>>((ref) {
  final balances =
      ref.watch(accountBalancesProvider).value ?? const <AccountBalance>[];
  return {for (final balance in balances) balance.accountId: balance.balance};
});

/// La suma de los saldos de las cuentas no archivadas ("Te queda").
final totalBalanceProvider = Provider<int>((ref) {
  final accounts = ref.watch(activeAccountsProvider);
  final balances = ref.watch(balanceByAccountProvider);
  return accounts.fold(
    0,
    (total, account) =>
        total + (balances[account.id] ?? account.openingBalance),
  );
});
