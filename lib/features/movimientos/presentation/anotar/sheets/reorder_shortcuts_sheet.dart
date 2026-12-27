import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/shortcut_grid.dart';

/// Abre la hoja para cambiar de lugar los atajos y devuelve el nuevo orden.
Future<List<String>?> showReorderShortcutsSheet(
  BuildContext context, {
  required List<Shortcut> shortcuts,
  required List<Category> categories,
}) {
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) =>
        ReorderShortcutsSheet(shortcuts: shortcuts, categories: categories),
  );
}

/// Hoja para reordenar los atajos arrastrándolos.
class ReorderShortcutsSheet extends StatefulWidget {
  const new({required this.shortcuts, required this.categories, super.key});

  final List<Shortcut> shortcuts;
  final List<Category> categories;

  @override
  State<ReorderShortcutsSheet> createState() => _ReorderShortcutsSheetState();
}

class _ReorderShortcutsSheetState extends State<ReorderShortcutsSheet> {
  late final List<Shortcut> _items;

  @override
  void initState() {
    super.initState();
    _items = [...widget.shortcuts];
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      final item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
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
            Text('Cambiar de lugar', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: ReorderableListView.builder(
                shrinkWrap: true,
                buildDefaultDragHandles: false,
                itemCount: _items.length,
                onReorderItem: _onReorder,
                itemBuilder: (context, index) {
                  final shortcut = _items[index];
                  return Padding(
                    key: ValueKey(shortcut.id),
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: tokens.colors.card,
                        borderRadius: BorderRadius.circular(AppRadius.badge),
                        border: Border.all(color: tokens.colors.border),
                      ),
                      child: Row(
                        children: [
                          ShortcutIconBox(
                            icon: shortcutIconFor(shortcut, widget.categories),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              shortcut.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ReorderableDragStartListener(
                            index: index,
                            child: Icon(
                              Icons.drag_handle,
                              color: tokens.colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context)
                      .pop(_items.map((shortcut) => shortcut.id).toList()),
              child: const Text('Listo'),
            ),
          ],
        ),
      ),
    );
  }
}
