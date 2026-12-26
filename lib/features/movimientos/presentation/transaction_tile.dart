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
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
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
