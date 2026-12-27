import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/category_icons.dart';

/// Alto de las tarjetas de atajo.
const double shortcutCardHeight = 76;

/// Separación entre las tarjetas de atajo.
const double _shortcutGap = 8;

/// Ícono de un atajo: el suyo si lo tiene, si no el de su categoría.
IconData shortcutIconFor(Shortcut shortcut, List<Category> categories) {
  final key = shortcut.icon;
  if (key != null && shortcutIconOptions.containsKey(key)) {
    return shortcutIconOptions[key]!;
  }
  final category = categories
      .where((category) => category.id == shortcut.categoryId)
      .firstOrNull;
  return iconForCategoryName(category?.name ?? '');
}

/// Nombre de la cuenta de un atajo, si todavía existe.
String? shortcutAccountNameFor(Shortcut shortcut, List<Account> accounts) {
  final id = shortcut.accountId;
  if (id == null) {
    return null;
  }
  return accounts
      .where((account) => account.id == id)
      .map((account) => account.name)
      .firstOrNull;
}

/// Cuadrícula de 2 columnas con las tarjetas de atajo, "Ver todos" y "Crear".
class ShortcutGrid extends StatelessWidget {
  const new({
    required this.shortcuts,
    required this.accounts,
    required this.categories,
    required this.selectedShortcutId,
    required this.justUsedIds,
    required this.onTap,
    required this.onLongPress,
    required this.onSeeAll,
    required this.onCreate,
    super.key,
  });

  final List<Shortcut> shortcuts;
  final List<Account> accounts;
  final List<Category> categories;
  final String? selectedShortcutId;
  final Set<String> justUsedIds;
  final ValueChanged<Shortcut> onTap;
  final ValueChanged<Shortcut> onLongPress;
  final VoidCallback onSeeAll;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final showSeeAll = shortcuts.length > 6;
    final visible = showSeeAll ? shortcuts.take(5).toList() : shortcuts;
    final cards = <Widget>[
      for (final shortcut in visible)
        ShortcutCard(
          shortcut: shortcut,
          icon: shortcutIconFor(shortcut, categories),
          accountName: shortcutAccountNameFor(shortcut, accounts),
          justUsed: justUsedIds.contains(shortcut.id),
          selected: selectedShortcutId == shortcut.id,
          onTap: () => onTap(shortcut),
          onLongPress: () => onLongPress(shortcut),
        ),
      if (showSeeAll) _VerTodosCard(count: shortcuts.length, onTap: onSeeAll),
      _CreateShortcutCard(onTap: onCreate),
    ];
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += 2) {
      final right = i + 1 < cards.length ? cards[i + 1] : null;
      rows.add(
        Row(
          children: [
            Expanded(child: cards[i]),
            const SizedBox(width: _shortcutGap),
            Expanded(child: right ?? const SizedBox()),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: _shortcutGap),
          SizedBox(height: shortcutCardHeight, child: rows[i]),
        ],
      ],
    );
  }
}

/// Cuadro con un ícono sobre el tinte del color principal.
class ShortcutIconBox extends StatelessWidget {
  const new({required this.icon, super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    const size = 36.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tokens.accentTint,
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
      child: Icon(icon, size: size * 0.5, color: tokens.accentOnSurface),
    );
  }
}

/// Una tarjeta de atajo. Un toque la usa; mantenerla presionada la edita.
class ShortcutCard extends StatelessWidget {
  const new({
    required this.shortcut,
    required this.icon,
    required this.accountName,
    required this.justUsed,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final Shortcut shortcut;
  final IconData icon;
  final String? accountName;
  final bool justUsed;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.card);
    final highlighted = selected || justUsed;
    final amount = shortcut.amount;
    final subtitle = amount == null
        ? 'Monto variable'
        : '${formatCop(amount)}${accountName == null ? '' : ' · $accountName'}';
    return Material(
      color: selected ? tokens.accentTint : tokens.colors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: highlighted ? tokens.accent : tokens.colors.border,
              width: highlighted ? 2 : 1,
            ),
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  ShortcutIconBox(icon: icon),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shortcut.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            color: tokens.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (justUsed)
                Positioned(
                  top: 4,
                  right: 0,
                  child: Icon(
                    Icons.check_circle,
                    size: 18,
                    color: tokens.colors.positive,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tarjeta "Ver todos (n)" para abrir la hoja con todos los atajos.
class _VerTodosCard extends StatelessWidget {
  const new({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.card);
    return Material(
      color: tokens.colors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: tokens.colors.border),
          ),
          child: Text(
            'Ver todos ($count)',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: tokens.accentOnSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta "+ Crear atajo", con borde punteado y sin fondo.
class _CreateShortcutCard extends StatelessWidget {
  const new({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.card);
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: tokens.colors.controlBorder,
        radius: AppRadius.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 18, color: tokens.accentOnSurface),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Crear atajo',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: tokens.accentOnSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Estado vacío: no hay atajos todavía.
class EmptyShortcuts extends StatelessWidget {
  const new({required this.onCreate, super.key});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tokens.colors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: tokens.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Guarda aquí lo que pagas seguido y anótalo con un toque',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: tokens.colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: onCreate,
            child: const Text('Crear mi primer atajo'),
          ),
        ],
      ),
    );
  }
}

/// Borde punteado para la tarjeta "+ Crear atajo".
class _DashedBorderPainter extends CustomPainter {
  const new({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 6.0;
    const gap = 4.0;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dash;
        final end = next > metric.length ? metric.length : next;
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
