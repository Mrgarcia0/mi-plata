import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/atajos/application/shortcuts_providers.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/anotar_controller.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/sheets/reorder_shortcuts_sheet.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/sheets/shortcut_form_sheet.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/sheets/shortcut_options_sheet.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/section_header.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/shortcut_grid.dart';

/// Fondo oscuro del aviso "… anotado", igual en claro y en oscuro.
const Color _darkSnackBar = Color(0xFF1B1A17);

/// El bloque "Lo de siempre": la cuadrícula de atajos y sus acciones.
class ShortcutSection extends ConsumerStatefulWidget {
  const new({
    required this.controller,
    required this.shortcuts,
    required this.accounts,
    required this.categories,
    required this.onLoadShortcut,
    required this.onLoadShortcutForAnotherAmount,
    super.key,
  });

  final AnotarController controller;
  final List<Shortcut> shortcuts;
  final List<Account> accounts;
  final List<Category> categories;

  /// Carga un atajo de monto variable (deja la categoría y la cuenta listas).
  final ValueChanged<Shortcut> onLoadShortcut;

  /// Carga un atajo dejando el monto vacío para escribir uno nuevo.
  final ValueChanged<Shortcut> onLoadShortcutForAnotherAmount;

  @override
  ConsumerState<ShortcutSection> createState() => _ShortcutSectionState();
}

class _ShortcutSectionState extends ConsumerState<ShortcutSection> {
  /// Atajos recién usados: muestran el ✓ verde por un momento.
  final Set<String> _justUsed = {};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.shortcuts.isEmpty)
          EmptyShortcuts(onCreate: _openCreateShortcut)
        else
          ShortcutGrid(
            shortcuts: widget.shortcuts,
            accounts: widget.accounts,
            categories: widget.categories,
            selectedShortcutId: widget.controller.selectedShortcutId,
            justUsedIds: _justUsed,
            onTap: _onShortcutTap,
            onLongPress: _openShortcutMenu,
            onSeeAll: _openSeeAll,
            onCreate: _openCreateShortcut,
          ),
        const SizedBox(height: AppSpacing.md),
        const SectionSeparator(label: 'O anota otro'),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }

  Future<void> _onShortcutTap(Shortcut shortcut) async {
    // Un atajo de monto variable no anota nada por sí solo: solo deja listos
    // la categoría y la cuenta para escribir el monto.
    if (shortcut.amount == null) {
      widget.onLoadShortcut(shortcut);
      return;
    }
    await _useShortcut(shortcut);
  }

  /// Usa un atajo con monto fijo: crea el movimiento y ofrece deshacerlo.
  Future<void> _useShortcut(Shortcut shortcut) async {
    final amount = shortcut.amount;
    if (amount == null) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    try {
      final transactionId = await ref
          .read(shortcutsProvider.notifier)
          .use(shortcut);
      if (!mounted) {
        return;
      }
      unawaited(HapticFeedback.lightImpact());
      setState(() => _justUsed.add(shortcut.id));
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            setState(() => _justUsed.remove(shortcut.id));
          }
        }),
      );
      final signed = formatSignedAmount(amount, shortcut.direction);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: _darkSnackBar,
            content: Text(
              '${shortcut.name} · $signed anotado',
              style: const TextStyle(color: Colors.white),
            ),
            action: transactionId == null
                ? null
                : SnackBarAction(
                    label: 'Deshacer',
                    textColor: Colors.white,
                    onPressed: () => unawaited(
                      ref
                          .read(transactionsProvider.notifier)
                          .delete(transactionId),
                    ),
                  ),
          ),
        );
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(messageForError(error))));
    }
  }

  /// Menú que sale al mantener presionado un atajo.
  Future<void> _openShortcutMenu(Shortcut shortcut) async {
    final categories = ref.read(categoriesProvider).value ?? const <Category>[];
    final accounts = ref.read(activeAccountsProvider);
    final categoryName = categories
        .where((category) => category.id == shortcut.categoryId)
        .map((category) => category.name)
        .firstOrNull;
    final action = await showShortcutOptionsSheet(
      context,
      shortcut: shortcut,
      icon: shortcutIconFor(shortcut, categories),
      categoryName: categoryName,
      accountName: shortcutAccountNameFor(shortcut, accounts),
    );
    if (!mounted || action == null) {
      return;
    }
    switch (action) {
      case ShortcutAction.edit:
        await _openCreateShortcut(shortcut: shortcut);
      case ShortcutAction.anotherAmount:
        widget.onLoadShortcutForAnotherAmount(shortcut);
      case ShortcutAction.reorder:
        await _openReorderShortcuts();
      case ShortcutAction.delete:
        await _confirmDeleteShortcut(shortcut);
    }
  }

  /// Abre la hoja "Nuevo atajo" (o "Editar atajo" si viene [shortcut]).
  Future<void> _openCreateShortcut({Shortcut? shortcut}) async {
    final categories = ref.read(
      categoriesByDirectionProvider(widget.controller.direction),
    );
    final accounts = ref.read(activeAccountsProvider);
    final existing = ref.read(shortcutsProvider).value ?? const <Shortcut>[];
    final taken = existing
        .where((item) => item.id != shortcut?.id)
        .map((item) => item.name.toLowerCase())
        .toList();
    final draft = await showShortcutFormSheet(
      context,
      initial: shortcut,
      categories: categories,
      accounts: accounts,
      takenNames: taken,
    );
    if (!mounted || draft == null) {
      return;
    }
    final notifier = ref.read(shortcutsProvider.notifier);
    try {
      if (shortcut == null) {
        await notifier.create(
          name: draft.name,
          direction: widget.controller.direction,
          amount: draft.amount,
          categoryId: draft.categoryId,
          accountId: draft.accountId,
          icon: draft.icon,
        );
      } else {
        await notifier.edit(
          id: shortcut.id,
          name: draft.name,
          direction: shortcut.direction,
          amount: draft.amount,
          categoryId: draft.categoryId,
          accountId: draft.accountId,
          icon: draft.icon,
        );
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(messageForError(error))));
    }
  }

  Future<void> _openSeeAll() async {
    final categories = ref.read(categoriesProvider).value ?? const <Category>[];
    final accounts = ref.read(activeAccountsProvider);
    final shortcuts = ref.read(
      shortcutsByDirectionProvider(widget.controller.direction),
    );
    final picked = await showAllShortcutsSheet(
      context,
      shortcuts: shortcuts,
      categories: categories,
      accounts: accounts,
    );
    if (!mounted || picked == null) {
      return;
    }
    await _onShortcutTap(picked);
  }

  Future<void> _openReorderShortcuts() async {
    final shortcuts = ref.read(
      shortcutsByDirectionProvider(widget.controller.direction),
    );
    final ordered = await showReorderShortcutsSheet(
      context,
      shortcuts: shortcuts,
      categories: ref.read(categoriesProvider).value ?? const <Category>[],
    );
    if (!mounted || ordered == null) {
      return;
    }
    await ref.read(shortcutsProvider.notifier).reorder(ordered);
  }

  Future<void> _confirmDeleteShortcut(Shortcut shortcut) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar atajo?'),
        content: Text('Se quitará "${shortcut.name}".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) {
      return;
    }
    await ref.read(shortcutsProvider.notifier).remove(shortcut.id);
  }
}
