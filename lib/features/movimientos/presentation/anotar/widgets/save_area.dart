import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';

/// Botón "Guardar" ancho, con el detalle de lo que falta debajo.
class SaveArea extends StatelessWidget {
  const new({
    required this.enabled,
    required this.saving,
    required this.missingText,
    required this.onSave,
    super.key,
  });

  final bool enabled;
  final bool saving;
  final String? missingText;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final missing = missingText;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 50,
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: enabled ? onSave : null,
              child: Text(saving ? 'Guardando…' : 'Guardar'),
            ),
          ),
          if (missing != null) ...[
            const SizedBox(height: 6),
            Text(
              missing,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

/// Casilla "Guardar también como atajo".
class SaveAlsoRow extends StatelessWidget {
  const new({required this.value, required this.onChanged, super.key});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(AppRadius.field),
      child: Row(
        children: [
          Checkbox(
            value: value,
            onChanged: (next) => onChanged(next ?? false),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              'Guardar también como atajo',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: tokens.colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
