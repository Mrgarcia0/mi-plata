import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';

/// Ficha de elección (categoría, cuenta, día o "Variable").
class Choice extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.badge);
    return Material(
      color: selected ? tokens.accentTint : tokens.colors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: AppSizes.chip,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? tokens.accent : tokens.colors.controlBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected
                  ? tokens.accentOnSurface
                  : tokens.colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
