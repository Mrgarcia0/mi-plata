import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/anotar_controller.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/category_icons.dart';

/// Campo del monto con el botón de categoría a la derecha.
class AmountField extends StatelessWidget {
  const new({
    required this.amount,
    required this.direction,
    required this.category,
    required this.onCategory,
    super.key,
  });

  final int amount;
  final MovementDirection direction;
  final Category? category;
  final VoidCallback onCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final isEmpty = amount == 0;
    final isExpense = direction == MovementDirection.gasto;
    final text = isEmpty ? formatCop(0) : formatSignedAmount(amount, direction);
    final color = isEmpty
        ? tokens.colors.textSecondary
        : isExpense
        ? tokens.colors.textPrimary
        : tokens.colors.positive;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: tokens.colors.card,
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(color: tokens.accent, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: theme.textTheme.titleLarge?.fontFamily,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _CategoryChip(category: category, onTap: onCategory),
        ],
      ),
    );
  }
}

/// Botón "Categoría ▾" dentro del campo del monto.
class _CategoryChip extends StatelessWidget {
  const new({required this.category, required this.onTap});

  final Category? category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.badge);
    final current = category;
    final selected = current != null;
    final foreground = selected
        ? tokens.accentOnSurface
        : tokens.colors.textPrimary;
    return Material(
      color: selected ? tokens.accentTint : tokens.colors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? tokens.accent : tokens.colors.controlBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(
                  iconForCategoryName(current.name),
                  size: 18,
                  color: foreground,
                ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 88),
                  child: Text(
                    current.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                ),
              ] else ...[
                Text(
                  'Categoría',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.expand_more,
                  size: 18,
                  color: tokens.colors.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
