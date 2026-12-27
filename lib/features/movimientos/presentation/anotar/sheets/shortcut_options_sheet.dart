import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/shortcut_grid.dart';

/// Qué se eligió en el menú de un atajo.
enum ShortcutAction { edit, anotherAmount, reorder, delete }

/// Abre el menú de un atajo (al mantenerlo presionado) y devuelve lo elegido.
Future<ShortcutAction?> showShortcutOptionsSheet(
  BuildContext context, {
  required Shortcut shortcut,
  required IconData icon,
  required String? categoryName,
  required String? accountName,
}) {
  return showModalBottomSheet<ShortcutAction>(
    context: context,
    showDragHandle: true,
    builder: (context) => ShortcutOptionsSheet(
      shortcut: shortcut,
      icon: icon,
      categoryName: categoryName,
      accountName: accountName,
    ),
  );
}

/// Menú que sale al mantener presionado un atajo.
class ShortcutOptionsSheet extends StatelessWidget {
  const new({
    required this.shortcut,
    required this.icon,
    required this.categoryName,
    required this.accountName,
    super.key,
  });

  final Shortcut shortcut;
  final IconData icon;
  final String? categoryName;
  final String? accountName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = shortcut.amount;
    final times = shortcut.useCount == 1 ? 'vez' : 'veces';
    final details = [
      if (amount == null) 'Monto variable' else formatCop(amount),
      ?categoryName,
      ?accountName,
      'usado ${shortcut.useCount} $times',
    ].join(' · ');
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                0,
                AppSpacing.screen,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  ShortcutIconBox(icon: icon),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shortcut.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          details,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            _MenuOption(
              icon: Icons.edit_outlined,
              label: 'Editar atajo',
              onTap: () => Navigator.of(context).pop(ShortcutAction.edit),
            ),
            _MenuOption(
              icon: Icons.edit_note_outlined,
              label: 'Anotar con otro monto',
              onTap: () =>
                  Navigator.of(context).pop(ShortcutAction.anotherAmount),
            ),
            _MenuOption(
              icon: Icons.swap_vert,
              label: 'Cambiar de lugar',
              onTap: () => Navigator.of(context).pop(ShortcutAction.reorder),
            ),
            _MenuOption(
              icon: Icons.delete_outline,
              label: 'Eliminar atajo',
              danger: true,
              onTap: () => Navigator.of(context).pop(ShortcutAction.delete),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una opción del menú de un atajo.
class _MenuOption extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final color = danger ? theme.colorScheme.error : tokens.colors.textPrimary;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
      onTap: onTap,
    );
  }
}

/// Abre la hoja con todos los atajos y devuelve el elegido.
Future<Shortcut?> showAllShortcutsSheet(
  BuildContext context, {
  required List<Shortcut> shortcuts,
  required List<Category> categories,
  required List<Account> accounts,
}) {
  return showModalBottomSheet<Shortcut>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => AllShortcutsSheet(
      shortcuts: shortcuts,
      categories: categories,
      accounts: accounts,
    ),
  );
}

/// Hoja con todos los atajos de una dirección.
class AllShortcutsSheet extends StatelessWidget {
  const new({
    required this.shortcuts,
    required this.categories,
    required this.accounts,
    super.key,
  });

  final List<Shortcut> shortcuts;
  final List<Category> categories;
  final List<Account> accounts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
            Text('Todos los atajos', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final shortcut in shortcuts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: SizedBox(
                          height: shortcutCardHeight,
                          child: ShortcutCard(
                            shortcut: shortcut,
                            icon: shortcutIconFor(shortcut, categories),
                            accountName: shortcutAccountNameFor(
                              shortcut,
                              accounts,
                            ),
                            justUsed: false,
                            selected: false,
                            onTap: () => Navigator.of(context).pop(shortcut),
                            onLongPress: () {},
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
