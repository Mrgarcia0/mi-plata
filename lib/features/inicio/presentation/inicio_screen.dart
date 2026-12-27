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
import 'package:mi_plata/features/movimientos/domain/movement_group.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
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
    final pendingAsync = ref.watch(pendingTransactionsProvider);
    if (pendingAsync.hasError) {
      debugPrint('No se pudieron cargar los pendientes: ${pendingAsync.error}');
      return ErrorRetryView(
        error: pendingAsync.error!,
        onRetry: () => ref.invalidate(pendingTransactionsProvider),
      );
    }
    final pending = pendingAsync.value ?? const [];
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final accountNames = {
      for (final account in accounts) account.id: account.name,
    };
    final categoryNames = {
      for (final category in categories) category.id: category.name,
    };
    final todayGroups = groupByTransfer(today);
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
        if (pending.isNotEmpty) ...[
          _PendingCard(
            count: pending.length,
            onTap: () => context.push(AppRoutes.confirmar),
          ),
          const SizedBox(height: 24),
        ],
        Text('Hoy', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Card(
          child: todayGroups.isEmpty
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
                    for (var i = 0; i < todayGroups.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      _todayRow(
                        context,
                        todayGroups[i],
                        accountNames,
                        categoryNames,
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  /// La fila de un movimiento (o transferencia) de "Hoy".
  Widget _todayRow(
    BuildContext context,
    MovementGroup group,
    Map<String, String> accountNames,
    Map<String, String> categoryNames,
  ) {
    if (group.isTransfer) {
      return TransferTile(
        fromName: accountNames[group.source.accountId] ?? 'Sin cuenta',
        toName: accountNames[group.destination.accountId] ?? 'Sin cuenta',
        amount: group.movement.amount,
        onTap: () =>
            context.push(AppRoutes.confirmar, extra: group.transferGroupId),
      );
    }
    final transaction = group.movement;
    return TransactionTile(
      transaction: transaction,
      accountName: accountNames[transaction.accountId] ?? 'Sin cuenta',
      categoryName: transaction.categoryId == null
          ? 'Sin categoría'
          : categoryNames[transaction.categoryId] ?? 'Sin categoría',
      onTap: () => context.push(
        transaction.status == TransactionStatus.pendiente
            ? AppRoutes.confirmar
            : AppRoutes.anotar,
        extra: transaction.status == TransactionStatus.pendiente
            ? transaction.id
            : transaction,
      ),
    );
  }
}

/// Tarjeta de Inicio que avisa cuántos movimientos están por confirmar.
class _PendingCard extends StatelessWidget {
  const new({required this.count, required this.onTap});

  /// Cuántos movimientos hay por confirmar.
  final int count;

  /// Qué hacer al tocar la tarjeta.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.card);
    final noun = count == 1 ? 'movimiento' : 'movimientos';
    return Material(
      color: tokens.accentTint,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tokens.accent,
                ),
                child: Icon(
                  Icons.notifications_active_outlined,
                  size: 22,
                  color: tokens.onAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count $noun por confirmar',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: tokens.accentOnSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Detectados de tus notificaciones',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: tokens.accentOnSurface),
            ],
          ),
        ),
      ),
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
