import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_theme.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/app/widgets/app_badge.dart';
import 'package:mi_plata/core/utils/dates.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/core/widgets/error_retry_view.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/inicio/domain/daily_budget.dart';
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
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _InicioHeader(),
            Expanded(
              child: accountsAsync.when(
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
            ),
          ],
        ),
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

/// Encabezado de Inicio: el cuadro con la inicial, el nombre y los ajustes.
class _InicioHeader extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        12,
        AppSpacing.screen,
        8,
      ),
      child: Row(
        children: [
          const AppBadge(),
          const SizedBox(width: 10),
          Expanded(child: Text(appName, style: theme.textTheme.titleMedium)),
          IconButton(
            tooltip: 'Mi app',
            onPressed: () => context.go(AppRoutes.miApp),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
    );
  }
}

class _Home extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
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
    final now = DateTime.now();
    final perDay = dailyBudget(total, now: now);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        8,
        AppSpacing.screen,
        96,
      ),
      children: [
        Text('Te queda para el mes', style: theme.textTheme.bodySmall),
        const SizedBox(height: 6),
        Text(formatCop(total), style: theme.textTheme.displaySmall),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            style: theme.textTheme.bodySmall,
            children: [
              const TextSpan(text: 'Unos '),
              TextSpan(
                text: '${formatCop(perDay)} por día',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tokens.colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(text: ' hasta el ${formatMonthEndLabelEs(now)}'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Hoy', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Card(
          child: today.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Hoy no has anotado nada todavía.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: tokens.colors.textSecondary,
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < today.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      TransactionTile(
                        transaction: today[i],
                        accountName:
                            accountNames[today[i].accountId] ?? 'Sin cuenta',
                        categoryName: today[i].categoryId == null
                            ? 'Sin categoría'
                            : categoryNames[today[i].categoryId] ??
                                  'Sin categoría',
                        onTap: () =>
                            context.push(AppRoutes.anotar, extra: today[i]),
                      ),
                    ],
                  ],
                ),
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
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        8,
        AppSpacing.screen,
        96,
      ),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(
                  Icons.savings_outlined,
                  size: 56,
                  color: tokens.accentOnSurface,
                ),
                const SizedBox(height: 12),
                Text(
                  'Cuéntame dónde tienes tu plata para empezar.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onCreate,
                    child: const Text('Crea tu primera cuenta'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
