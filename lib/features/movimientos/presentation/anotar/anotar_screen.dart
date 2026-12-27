import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/utils/dates.dart';
import 'package:mi_plata/features/atajos/application/shortcuts_providers.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/anotar_controller.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/save_transaction.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/sheets/account_date_sheet.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/sheets/category_sheet.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/sheets/note_sheet.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/amount_field.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/amount_keypad.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/app_bar.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/context_line.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/save_area.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/section_header.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/shortcut_section.dart';

/// Registro rápido de un gasto o un ingreso.
///
/// Arriba viven los atajos de "lo de siempre" y abajo el formulario para
/// anotar otro movimiento. El mismo formulario sirve para editar uno existente.
class AnotarScreen extends ConsumerStatefulWidget {
  const new({this.transaction, this.confirmOnSave = false, super.key});

  /// Movimiento a editar. Si es `null`, se está anotando uno nuevo.
  final Transaction? transaction;

  /// Si al guardar la edición el movimiento debe quedar confirmado.
  final bool confirmOnSave;

  @override
  ConsumerState<AnotarScreen> createState() => _AnotarScreenState();
}

class _AnotarScreenState extends ConsumerState<AnotarScreen> {
  late final AnotarController _controller;
  late final TextEditingController _noteController;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _controller = AnotarController(transaction: transaction);
    _noteController = TextEditingController(text: transaction?.note ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  /// La cuenta a usar: la elegida, la última usada o la primera.
  String? _accountId(List<Account> accounts) => _controller.resolveAccountId(
    accounts,
    lastUsedAccountId: ref.read(lastUsedAccountIdProvider),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final accounts = ref.watch(activeAccountsProvider);
    final categories = ref.watch(
      categoriesByDirectionProvider(_controller.direction),
    );
    final shortcuts = ref.watch(
      shortcutsByDirectionProvider(_controller.direction),
    );
    final selectedShortcutId = _controller.selectedShortcutId;
    final selectedShortcut = selectedShortcutId == null
        ? null
        : shortcuts
              .where((shortcut) => shortcut.id == selectedShortcutId)
              .firstOrNull;
    final accountId = _accountId(accounts);
    final accountName = accounts
        .where((account) => account.id == accountId)
        .map((account) => account.name)
        .firstOrNull;
    final selectedCategory = categories
        .where((category) => category.id == _controller.categoryId)
        .firstOrNull;
    final hasAmount = _controller.hasAmount;
    final hasCategory = _controller.hasCategory;
    final showFrom = hasAmount || hasCategory;
    final showSaveAlso = hasAmount && hasCategory && !_isEditing;
    final variableHint =
        selectedShortcut != null && selectedShortcut.amount == null
        ? '${selectedShortcut.name} no tiene monto fijo: escribe cuánto fue'
        : null;

    return Scaffold(
      appBar: AnotarAppBar(
        isEditing: _isEditing,
        hasNote: _noteController.text.trim().isNotEmpty,
        direction: _controller.direction,
        onDirectionChanged: _onDirectionChanged,
        onNote: _openNoteSheet,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: Column(
            children: [
              if (!_isEditing) ...[
                const SizedBox(height: AppSpacing.sm),
                const SectionHeader(
                  title: 'Lo de siempre',
                  subtitle: 'Un toque y queda anotado',
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: ShortcutSection(
                      controller: _controller,
                      shortcuts: shortcuts,
                      accounts: accounts,
                      categories: categories,
                      onLoadShortcut: _loadShortcut,
                      onLoadShortcutForAnotherAmount:
                          _loadShortcutForAnotherAmount,
                    ),
                  ),
                ),
              ] else
                const Spacer(),
              AmountField(
                amount: _controller.amount,
                direction: _controller.direction,
                category: selectedCategory,
                onCategory: _openCategorySheet,
              ),
              if (variableHint != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: tokens.colors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        variableHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (showFrom) ...[
                const SizedBox(height: 2),
                ContextLine(
                  accountName: accountName ?? 'Cuenta',
                  dateLabel: formatDayLabelEs(
                    _controller.date,
                    now: DateTime.now(),
                  ),
                  onTap: () => _openAccountDateSheet(accounts),
                ),
              ],
              if (showSaveAlso)
                SaveAlsoRow(
                  value: _controller.saveAsShortcut,
                  onChanged: (value) =>
                      setState(() => _controller.saveAsShortcut = value),
                ),
              const SizedBox(height: AppSpacing.sm),
              AmountKeypad(onKey: _onKey),
              SaveArea(
                enabled: _controller.canSave(accountId),
                saving: _controller.saving,
                missingText: _controller.missingText(accountId),
                onSave: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onDirectionChanged(MovementDirection direction) {
    setState(() => _controller.setDirection(direction));
  }

  /// Carga un atajo de monto variable y refresca la pantalla.
  void _loadShortcut(Shortcut shortcut) {
    setState(() => _controller.loadShortcut(shortcut));
  }

  /// Carga un atajo dejando el monto vacío y refresca la pantalla.
  void _loadShortcutForAnotherAmount(Shortcut shortcut) {
    setState(() => _controller.loadShortcutForAnotherAmount(shortcut));
  }

  Future<void> _openCategorySheet() async {
    final categories = ref.read(
      categoriesByDirectionProvider(_controller.direction),
    );
    final picked = await showCategorySheet(
      context,
      categories: categories,
      amount: _controller.amount,
      direction: _controller.direction,
    );
    if (!mounted || picked == null) {
      return;
    }
    setState(() => _controller.categoryId = picked);
  }

  Future<void> _openAccountDateSheet(List<Account> accounts) async {
    final balances = ref.read(balanceByAccountProvider);
    final result = await showAccountDateSheet(
      context,
      accounts: accounts,
      balances: balances,
      accountId: _accountId(accounts),
      date: _controller.date,
    );
    if (!mounted || result == null) {
      return;
    }
    setState(
      () => _controller.setAccountDate(
        accountId: result.accountId,
        date: result.date,
      ),
    );
  }

  /// Abre la hoja para escribir la nota del movimiento que se está editando.
  Future<void> _openNoteSheet() async {
    final note = await showNoteSheet(context, initial: _noteController.text);
    if (!mounted || note == null) {
      return;
    }
    setState(() => _noteController.text = note);
  }

  void _onKey(String key) {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      if (key == AmountKeypad.backspaceKey) {
        _controller.backspace();
      } else {
        _controller.press(key);
      }
    });
  }

  Future<void> _save() => saveAnotarTransaction(
    context: context,
    ref: ref,
    controller: _controller,
    note: _noteController.text.trim(),
    transaction: widget.transaction,
    confirmOnSave: widget.confirmOnSave,
    onSaving: (value) => setState(() => _controller.saving = value),
  );
}
