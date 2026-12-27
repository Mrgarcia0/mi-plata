import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';

/// Barra superior de Anotar: volver, título y el selector o el botón de Nota.
class AnotarAppBar extends StatelessWidget implements PreferredSizeWidget {
  const new({
    required this.isEditing,
    required this.hasNote,
    required this.direction,
    required this.onDirectionChanged,
    required this.onNote,
    super.key,
  });

  final bool isEditing;
  final bool hasNote;
  final MovementDirection direction;
  final ValueChanged<MovementDirection> onDirectionChanged;
  final VoidCallback onNote;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppBar(
      toolbarHeight: 56,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      title: Text(
        isEditing ? 'Editar' : 'Anotar',
        style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
      ),
      actions: [
        if (isEditing)
          IconButton(
            icon: Icon(
              hasNote ? Icons.sticky_note_2 : Icons.sticky_note_2_outlined,
            ),
            tooltip: 'Nota',
            onPressed: onNote,
          )
        else
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.screen),
            child: Center(
              child: DirectionToggle(
                direction: direction,
                onChanged: onDirectionChanged,
              ),
            ),
          ),
      ],
    );
  }
}

/// Selector pequeño Gasto / Ingreso para la barra superior.
class DirectionToggle extends StatelessWidget {
  const new({required this.direction, required this.onChanged, super.key});

  final MovementDirection direction;
  final ValueChanged<MovementDirection> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.badge);
    return Container(
      height: 30,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: tokens.colors.segmentTrack,
        borderRadius: radius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Segment(
            label: 'Gasto',
            selected: direction == MovementDirection.gasto,
            onTap: () => onChanged(MovementDirection.gasto),
          ),
          _Segment(
            label: 'Ingreso',
            selected: direction == MovementDirection.ingreso,
            onTap: () => onChanged(MovementDirection.ingreso),
          ),
        ],
      ),
    );
  }
}

/// Un lado del selector Gasto / Ingreso.
class _Segment extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.badge - 1);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? tokens.colors.card : Colors.transparent,
          borderRadius: radius,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected
                ? tokens.accentOnSurface
                : tokens.colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
