import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/core/widgets/error_retry_view.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';

/// Lista de cuentas con su saldo.
class CuentasScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis cuentas'),
        actions: [
          IconButton(
            tooltip: 'Nueva cuenta',
            onPressed: () => context.push(AppRoutes.cuentaNueva),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: accountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorRetryView(
          error: error,
          onRetry: () => ref.invalidate(accountsProvider),
        ),
        data: (accounts) {
          if (accounts.isEmpty) {
            return _EmptyAccounts(
              onCreate: () => context.push(AppRoutes.cuentaNueva),
            );
          }
          final balances = ref.watch(balanceByAccountProvider);
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              12,
              AppSpacing.screen,
              24,
            ),
            children: [
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < accounts.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      _AccountTile(
                        account: accounts[i],
                        balance:
                            balances[accounts[i].id] ??
                            accounts[i].openingBalance,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const new({required this.account, required this.balance});

  final Account account;
  final int balance;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: tokens.accentTint,
        child: Icon(
          Icons.account_balance_wallet_outlined,
          color: tokens.accentOnSurface,
        ),
      ),
      title: Text(account.name),
      subtitle: Text(_subtitle(account)),
      trailing: Text(
        formatCop(balance),
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
      onTap: () => context.push(AppRoutes.cuentaEditar, extra: account),
    );
  }

  String _subtitle(Account account) {
    final parts = <String>[account.kind.label];
    final institution = account.institution;
    if (institution != null && institution.trim().isNotEmpty) {
      parts.add(institution);
    }
    final last4 = account.last4;
    if (last4 != null && last4.isNotEmpty) {
      parts.add('•••• $last4');
    }
    if (account.archived) {
      parts.add('Archivada');
    }
    return parts.join(' · ');
  }
}

class _EmptyAccounts extends StatelessWidget {
  const new({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_balance_wallet_outlined, size: 56),
            const SizedBox(height: 12),
            const Text(
              'Todavía no tienes cuentas.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onCreate,
              child: const Text('Crear cuenta'),
            ),
          ],
        ),
      ),
    );
  }
}
