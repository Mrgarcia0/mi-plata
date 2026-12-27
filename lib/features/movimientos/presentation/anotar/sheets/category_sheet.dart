import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/anotar_controller.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/category_icons.dart';

/// Valor que devuelve la hoja de categoría al tocar "+ Nueva".
const String newCategoryValue = '__nueva__';

/// Abre la hoja "¿En qué fue?" y devuelve la categoría elegida.
///
/// Si se toca "+ Nueva" avisa que todavía no se puede crear y devuelve `null`.
Future<String?> showCategorySheet(
  BuildContext context, {
  required List<Category> categories,
  required int amount,
  required MovementDirection direction,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final picked = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => CategorySheet(
      categories: categories,
      amount: amount,
      direction: direction,
    ),
  );
  if (picked == null) {
    return null;
  }
  if (picked == newCategoryValue) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Pronto podrás crear categorías aquí.')),
    );
    return null;
  }
  return picked;
}

/// Hoja "¿En qué fue?" con las categorías en una cuadrícula de 3 columnas.
class CategorySheet extends StatelessWidget {
  const new({
    required this.categories,
    required this.amount,
    required this.direction,
    super.key,
  });

  final List<Category> categories;
  final int amount;
  final MovementDirection direction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final ordered = orderCategoriesForPicker(categories);
    final amountText = amount == 0
        ? formatCop(0)
        : formatSignedAmount(amount, direction);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '¿En qué fue?',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  amountText,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: tokens.colors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisExtent: 78,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                ),
                itemCount: ordered.length + 1,
                itemBuilder: (context, index) {
                  if (index == ordered.length) {
                    return _CategoryBox(
                      icon: Icons.add,
                      label: 'Nueva',
                      onTap: () => Navigator.of(context).pop(newCategoryValue),
                    );
                  }
                  final category = ordered[index];
                  return _CategoryBox(
                    icon: iconForCategoryName(category.name),
                    label: category.name,
                    onTap: () => Navigator.of(context).pop(category.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un cuadro de categoría dentro de la hoja "¿En qué fue?".
class _CategoryBox extends StatelessWidget {
  const new({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.badge);
    return Material(
      color: tokens.colors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: tokens.colors.controlBorder),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: tokens.accentOnSurface),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tokens.colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
