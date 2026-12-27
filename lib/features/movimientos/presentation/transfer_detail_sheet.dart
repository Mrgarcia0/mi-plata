import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/movement_group.dart';

/// Muestra el detalle de una transferencia y deja borrarla completa.
Future<void> showTransferDetailSheet(
  BuildContext context, {
  required MovementGroup group,
  required String Function(String accountId) accountNameOf,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) =>
        _TransferDetailSheet(group: group, accountNameOf: accountNameOf),
  );
}

/// Detalle de las dos patas de una transferencia, con el borrado completo.
class _TransferDetailSheet extends ConsumerWidget {
  const new({required this.group, required this.accountNameOf});

  final MovementGroup group;
  final String Function(String accountId) accountNameOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final source = group.source;
    final destination = group.destination;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Transferencia', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${accountNameOf(source.accountId)} → '
              '${accountNameOf(destination.accountId)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            _PartRow(
              label: 'Salió de ${accountNameOf(source.accountId)}',
              amount: source.amount,
              direction: MovementDirection.gasto,
              color: tokens.colors.textPrimary,
            ),
            const SizedBox(height: 8),
            _PartRow(
              label: 'Entró a ${accountNameOf(destination.accountId)}',
              amount: destination.amount,
              direction: MovementDirection.ingreso,
              color: tokens.colors.positive,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: FilledButton.tonalIcon(
                onPressed: () => unawaited(_delete(context, ref)),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Borrar transferencia'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final controller = ref.read(transactionsProvider.notifier);
    try {
      for (final transaction in group.transactions) {
        await controller.delete(transaction.id);
      }
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Transferencia borrada'),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => unawaited(_restore(ref, messenger)),
          ),
        ),
      );
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(messageForError(error))));
    }
  }

  Future<void> _restore(WidgetRef ref, ScaffoldMessengerState messenger) async {
    final controller = ref.read(transactionsProvider.notifier);
    try {
      for (final transaction in group.transactions) {
        await controller.restore(transaction.id);
      }
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(messageForError(error))));
    }
  }
}

/// Una de las dos patas de la transferencia, con su monto y su signo.
class _PartRow extends StatelessWidget {
  const new({
    required this.label,
    required this.amount,
    required this.direction,
    required this.color,
  });

  final String label;
  final int amount;
  final MovementDirection direction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sign = direction == MovementDirection.gasto ? '−' : '+';
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '$sign${formatCop(amount)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
