import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/utils/dates.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/movimientos/domain/pending_item.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/anotar_controller.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/category_icons.dart';

/// La sugerencia de categoría que se explica al confirmar.
typedef CategorySuggestion = ({String merchant, String categoryName});

/// Ordena las categorías para confirmar: la sugerida va primero.
List<Category> orderCategoriesWithSuggestion(
  List<Category> categories,
  String? suggestedId,
) {
  final ordered = orderCategoriesForPicker(categories);
  if (suggestedId == null) {
    return ordered;
  }
  final suggested = ordered
      .where((category) => category.id == suggestedId)
      .toList();
  if (suggested.isEmpty) {
    return ordered;
  }
  return [
    suggested.first,
    ...ordered.where((category) => category.id != suggestedId),
  ];
}

/// La página de confirmación de un pendiente: el monto, el detalle, las
/// categorías y los botones.
class ConfirmPage extends StatelessWidget {
  const new({
    required this.item,
    required this.index,
    required this.total,
    required this.accountNameOf,
    required this.categories,
    required this.selectedCategoryId,
    required this.suggestion,
    required this.busy,
    required this.onSelectCategory,
    required this.onConfirm,
    required this.onDiscard,
    required this.onEditAmount,
    super.key,
  });

  /// El pendiente que se está confirmando.
  final PendingItem item;

  /// Posición dentro de la cola (desde 0).
  final int index;

  /// Cuántos pendientes hay en total.
  final int total;

  /// El nombre de una cuenta por su id.
  final String Function(String accountId) accountNameOf;

  /// Las categorías a elegir, con la sugerida primero.
  final List<Category> categories;

  /// La categoría elegida, si hay.
  final String? selectedCategoryId;

  /// La sugerencia (para explicarla), si hay.
  final CategorySuggestion? suggestion;

  /// Si hay una acción en curso.
  final bool busy;

  final ValueChanged<String> onSelectCategory;
  final VoidCallback onConfirm;
  final VoidCallback onDiscard;
  final VoidCallback onEditAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTransfer = item.isTransfer;
    final canConfirm = !busy && (isTransfer || selectedCategoryId != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: Text(
            '${index + 1} de $total',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              12,
              AppSpacing.screen,
              24,
            ),
            children: [
              if (isTransfer)
                ..._transferSection(context)
              else
                ..._movementSection(context),
              const SizedBox(height: 28),
              SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: canConfirm ? onConfirm : null,
                  child: Text(
                    isTransfer ? 'Confirmar transferencia' : 'Confirmar',
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: busy ? null : onDiscard,
                child: Text(isTransfer ? 'No es mía' : 'No es mío'),
              ),
              if (!isTransfer)
                TextButton(
                  onPressed: busy ? null : onEditAmount,
                  child: const Text('Editar monto'),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _movementSection(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final movement = item.movement;
    final isExpense = movement.direction == MovementDirection.gasto;
    final merchant = movement.merchant?.trim();
    final last4 = movement.cardLast4?.trim();
    final detail = [
      if (merchant != null && merchant.isNotEmpty) merchant,
      accountNameOf(movement.accountId),
      if (last4 != null && last4.isNotEmpty) '*$last4',
      formatTimeHm(movement.occurredAt.toLocal()),
    ].join(' · ');
    final suggestion = this.suggestion;

    return [
      Text('Movimiento detectado', style: theme.textTheme.bodySmall),
      const SizedBox(height: 6),
      Text(
        formatSignedAmount(movement.amount, movement.direction),
        style: theme.textTheme.displaySmall?.copyWith(
          color: isExpense ? tokens.colors.textPrimary : tokens.colors.positive,
        ),
      ),
      const SizedBox(height: 6),
      Text(detail, style: theme.textTheme.bodySmall),
      const SizedBox(height: 24),
      Text('¿En qué fue?', style: theme.textTheme.titleMedium),
      const SizedBox(height: 12),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final category in categories)
            CategoryChip(
              category: category,
              selected: category.id == selectedCategoryId,
              onTap: () => onSelectCategory(category.id),
            ),
        ],
      ),
      if (suggestion != null) ...[
        const SizedBox(height: 10),
        Text(
          'Sugerido porque la última vez en ${suggestion.merchant} '
          'elegiste ${suggestion.categoryName}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: tokens.colors.textSecondary,
          ),
        ),
      ],
    ];
  }

  List<Widget> _transferSection(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final from = accountNameOf(item.source.accountId);
    final to = accountNameOf(item.destination.accountId);

    return [
      Center(
        child: Container(
          height: 56,
          width: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tokens.accentTint,
          ),
          child: Icon(
            Icons.swap_horiz,
            color: tokens.accentOnSurface,
            size: 28,
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        'Transferencia entre tus cuentas',
        textAlign: TextAlign.center,
        style: theme.textTheme.titleMedium,
      ),
      const SizedBox(height: 6),
      Text(
        '$from → $to',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall,
      ),
      const SizedBox(height: 6),
      Text(
        formatCop(item.movement.amount),
        textAlign: TextAlign.center,
        style: theme.textTheme.displaySmall?.copyWith(
          color: tokens.colors.textPrimary,
        ),
      ),
      const SizedBox(height: 12),
      Text(
        'No cambia lo que te queda: solo movió plata entre tus cuentas.',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          color: tokens.colors.textSecondary,
        ),
      ),
    ];
  }
}

/// Ficha de una categoría, con su ícono, para elegir "¿En qué fue?".
class CategoryChip extends StatelessWidget {
  const new({
    required this.category,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.pill);
    return Material(
      color: selected ? tokens.accentTint : tokens.colors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: AppSizes.chip,
          padding: const EdgeInsets.symmetric(horizontal: 14),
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
              Icon(
                iconForCategoryName(category.name),
                size: 18,
                color: selected
                    ? tokens.accentOnSurface
                    : tokens.colors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                category.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? tokens.accentOnSurface
                      : tokens.colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pantalla cuando ya no queda nada por confirmar.
class AllDoneView extends StatelessWidget {
  const new({required this.onGoHome, super.key});

  /// Qué hacer al tocar "Volver a Inicio".
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: tokens.accentOnSurface,
            ),
            const SizedBox(height: 16),
            Text('¡Todo al día!', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'No te queda nada por confirmar.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: tokens.colors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onGoHome,
              child: const Text('Volver a Inicio'),
            ),
          ],
        ),
      ),
    );
  }
}
