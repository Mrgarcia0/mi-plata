import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/core/widgets/error_retry_view.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/presentation/transaction_tile.dart';

/// Pestaña de resumen: cuánto te queda y los movimientos de hoy.
class InicioScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);
    final hasAccounts = accountsAsync.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Inicio')),
      body: accountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorRetryView(
          error: error,
          onRetry: () => ref
            ..invalidate(accountsProvider)
            ..invalidate(accountBalancesProvider),
        ),
        data: (accounts) {
          if (accounts.isEmpty) {
            return _NoAccounts(
              onCreate: () => context.push(AppRoutes.cuentaNueva),
            );
          }
          return const _Home();
        },
      ),
      floatingActionButton: hasAccounts
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.anotar),
              icon: const Icon(Icons.add),
              label: const Text('Anotar'),
            )
          : null,
    );
  }
}

class _Home extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(totalBalanceProvider);
    final today = ref.watch(todayTransactionsProvider);
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final accountNames = {
      for (final account in accounts) account.id: account.name,
    };
    final categoryNames = {
      for (final category in categories) category.id: category.name,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Te queda',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  formatCop(total),
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Movimientos de hoy',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (today.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Hoy no has anotado nada todavía.'),
          )
        else
          for (final transaction in today)
            TransactionTile(
              transaction: transaction,
              accountName: accountNames[transaction.accountId] ?? 'Sin cuenta',
              categoryName: transaction.categoryId == null
                  ? 'Sin categoría'
                  : categoryNames[transaction.categoryId] ?? 'Sin categoría',
              onTap: () => context.push(AppRoutes.anotar, extra: transaction),
            ),
      ],
    );
  }
}

class _NoAccounts extends StatelessWidget {
  const new({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.savings_outlined, size: 56),
            const SizedBox(height: 12),
            const Text(
              'Cuéntame dónde tienes tu plata para empezar.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onCreate,
              child: const Text('Crea tu primera cuenta'),
            ),
          ],
        ),
      ),
    );
  }
}
