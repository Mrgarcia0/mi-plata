import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';

/// Fila de un movimiento, usada en Inicio y en Movimientos.
///
/// Muestra el nombre (o la categoría si no hay nombre), debajo la categoría y
/// la cuenta, y a la derecha el monto: los ingresos en el color positivo con
/// un "+" y los gastos con un "−".
class TransactionTile extends StatelessWidget {
  const new({
    required this.transaction,
    required this.accountName,
    required this.categoryName,
    this.onTap,
    this.onLongPress,
    this.label,
    super.key,
  });

  /// El movimiento a mostrar.
  final Transaction transaction;

  /// Nombre de la cuenta del movimiento.
  final String accountName;

  /// Nombre de la categoría (o "Sin categoría").
  final String categoryName;

  /// Qué hacer al tocar la fila.
  final VoidCallback? onTap;

  /// Qué hacer al mantener presionada la fila.
  final VoidCallback? onLongPress;

  /// Etiqueta pequeña junto al nombre (por ejemplo "Por confirmar").
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final isExpense = transaction.direction == MovementDirection.gasto;
    final detail = transaction.merchant ?? transaction.note;
    final hasDetail = detail != null && detail.trim().isNotEmpty;
    final title = hasDetail ? detail.trim() : categoryName;
    final subtitle = '$categoryName · $accountName';
    final amount = isExpense
        ? formatCop(-transaction.amount)
        : '+${formatCop(transaction.amount)}';
    final amountColor = isExpense
        ? tokens.colors.textPrimary
        : tokens.colors.positive;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (label != null) ...[
                        const SizedBox(width: 8),
                        Flexible(child: RowLabel(text: label!)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              amount,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: amountColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fila de una transferencia entre cuentas propias: las dos patas en una sola
/// fila, con el monto sin signo porque no es ni gasto ni ingreso.
class TransferTile extends StatelessWidget {
  const new({
    required this.fromName,
    required this.toName,
    required this.amount,
    this.onTap,
    this.onLongPress,
    this.label,
    super.key,
  });

  /// Nombre de la cuenta de donde sale la plata.
  final String fromName;

  /// Nombre de la cuenta a donde entra la plata.
  final String toName;

  /// El monto que se movió, en pesos.
  final int amount;

  /// Qué hacer al tocar la fila.
  final VoidCallback? onTap;

  /// Qué hacer al mantener presionada la fila.
  final VoidCallback? onLongPress;

  /// Etiqueta pequeña junto al nombre (por ejemplo "Por confirmar").
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 12,
        ),
        child: Row(
          children: [
            Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tokens.accentTint,
              ),
              child: Icon(
                Icons.swap_horiz,
                size: 20,
                color: tokens.accentOnSurface,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Transferencia',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (label != null) ...[
                        const SizedBox(width: 8),
                        Flexible(child: RowLabel(text: label!)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$fromName → $toName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              formatCop(amount),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: tokens.colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Etiqueta pequeña ("Por confirmar") que va junto al nombre de la fila.
class RowLabel extends StatelessWidget {
  const new({required this.text, super.key});

  /// El texto de la etiqueta.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: tokens.accentTint,
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: tokens.accentOnSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
