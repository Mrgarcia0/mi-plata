import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/core/utils/dates.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/atajos/application/shortcuts_providers.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/amount_input.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';

/// Signo menos tipográfico (U+2212) que va delante de un gasto.
const String _minusSign = '\u2212';

/// Alto de las tarjetas de atajo.
const double _shortcutCardHeight = 76;

/// Separación entre las tarjetas de atajo.
const double _shortcutGap = 8;

/// Valor que devuelve la hoja de categoría al tocar "+ Nueva".
const String _newCategoryValue = '__nueva__';

/// Fondo oscuro del aviso "… anotado", igual en claro y en oscuro.
const Color _darkSnackBar = Color(0xFF1B1A17);

/// Lo que devuelve la hoja de cuenta y fecha: la cuenta y el día elegidos.
typedef _AccountDate = ({String? accountId, DateTime date});

/// Los 6 íconos que se pueden elegir para un atajo.
const Map<String, IconData> shortcutIconOptions = {
  'comida': Icons.restaurant,
  'mercado': Icons.shopping_cart,
  'transporte': Icons.directions_bus,
  'cafe': Icons.local_cafe,
  'regalo': Icons.card_giftcard,
  'otros': Icons.more_horiz,
};

/// Ícono de Material que corresponde al nombre de una categoría.
///
/// Si el nombre no está en la lista, devuelve un ícono genérico.
IconData iconForCategoryName(String name) {
  return switch (name.trim().toLowerCase()) {
    'comida' => Icons.restaurant,
    'mercado' => Icons.shopping_cart,
    'transporte' => Icons.directions_bus,
    'hogar' => Icons.home,
    'servicios' => Icons.receipt_long,
    'salidas' => Icons.celebration,
    'salud' => Icons.favorite,
    'sueldo' => Icons.payments,
    'transferencia' => Icons.swap_horiz,
    'ventas' => Icons.storefront,
    'otros' => Icons.more_horiz,
    _ => Icons.label_outline,
  };
}

/// Ordena las categorías para el registro: alfabético y "Otros" al final.
List<Category> orderCategoriesForPicker(List<Category> categories) {
  return [...categories]..sort((a, b) {
    final aName = a.name.toLowerCase();
    final bName = b.name.toLowerCase();
    final aOthers = aName == 'otros';
    final bOthers = bName == 'otros';
    if (aOthers != bOthers) {
      return aOthers ? 1 : -1;
    }
    return aName.compareTo(bName);
  });
}

/// Ícono de un atajo: el suyo si lo tiene, si no el de su categoría.
IconData _iconForShortcut(Shortcut shortcut, List<Category> categories) {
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
String? _accountNameFor(Shortcut shortcut, List<Account> accounts) {
  final id = shortcut.accountId;
  if (id == null) {
    return null;
  }
  return accounts
      .where((account) => account.id == id)
      .map((account) => account.name)
      .firstOrNull;
}

/// Qué se eligió en el menú de un atajo.
enum _ShortcutAction { edit, anotherAmount, reorder, delete }

/// Datos que devuelve el formulario de atajo.
class _ShortcutDraft {
  const new({
    required this.name,
    this.amount,
    this.categoryId,
    this.accountId,
    this.icon,
  });

  final String name;
  final int? amount;
  final String? categoryId;
  final String? accountId;
  final String? icon;
}

/// Registro rápido de un gasto o un ingreso.
///
/// Arriba viven los atajos de "lo de siempre" y abajo el formulario para
/// anotar otro movimiento. El mismo formulario sirve para editar uno existente.
class AnotarScreen extends ConsumerStatefulWidget {
  const new({this.transaction, super.key});

  /// Movimiento a editar. Si es `null`, se está anotando uno nuevo.
  final Transaction? transaction;

  @override
  ConsumerState<AnotarScreen> createState() => _AnotarScreenState();
}

class _AnotarScreenState extends ConsumerState<AnotarScreen> {
  late MovementDirection _direction;
  late AmountInput _amount;
  late final TextEditingController _noteController;
  String? _categoryId;
  String? _accountId;
  late DateTime _date;
  bool _saving = false;

  /// Atajo de monto variable que se está anotando (queda marcado).
  String? _selectedShortcutId;

  /// Si se guarda también como atajo.
  bool _saveAsShortcut = false;

  /// Atajos recién usados: muestran el ✓ verde por un momento.
  final Set<String> _justUsed = {};

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _direction = transaction?.direction ?? MovementDirection.gasto;
    _amount = AmountInput(transaction?.amount.toString() ?? '');
    _noteController = TextEditingController(text: transaction?.note ?? '');
    _categoryId = transaction?.categoryId;
    _accountId = transaction?.accountId;
    _date = transaction?.occurredAt.toLocal() ?? DateTime.now();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final accounts = ref.watch(activeAccountsProvider);
    final categories = ref.watch(categoriesByDirectionProvider(_direction));
    final shortcuts = ref.watch(shortcutsByDirectionProvider(_direction));
    final selectedShortcut = _selectedShortcutId == null
        ? null
        : shortcuts
              .where((shortcut) => shortcut.id == _selectedShortcutId)
              .firstOrNull;
    final accountId = _resolveAccountId(accounts);
    final accountName = accounts
        .where((account) => account.id == accountId)
        .map((account) => account.name)
        .firstOrNull;
    final selectedCategory = categories
        .where((category) => category.id == _categoryId)
        .firstOrNull;
    final canSave =
        _amount.value > 0 &&
        accountId != null &&
        _categoryId != null &&
        !_saving;
    final missingText = _missingText(accountId);
    final hasAmount = _amount.value > 0;
    final hasCategory = _categoryId != null;
    final showFrom = hasAmount || hasCategory;
    final showSaveAlso = hasAmount && hasCategory && !_isEditing;
    final variableHint =
        selectedShortcut != null && selectedShortcut.amount == null
        ? '${selectedShortcut.name} no tiene monto fijo: escribe cuánto fue'
        : null;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 56,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          _isEditing ? 'Editar' : 'Anotar',
          style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
        ),
        actions: [
          if (_isEditing)
            IconButton(
              icon: Icon(
                _noteController.text.trim().isEmpty
                    ? Icons.sticky_note_2_outlined
                    : Icons.sticky_note_2,
              ),
              tooltip: 'Nota',
              onPressed: _openNoteSheet,
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.screen),
              child: Center(
                child: _DirectionToggle(
                  direction: _direction,
                  onChanged: _onDirectionChanged,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: Column(
            children: [
              if (!_isEditing) ...[
                const SizedBox(height: AppSpacing.sm),
                const _SectionHeader(
                  title: 'Lo de siempre',
                  subtitle: 'Un toque y queda anotado',
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (shortcuts.isEmpty)
                          _EmptyShortcuts(onCreate: _openCreateShortcut)
                        else
                          _buildGrid(shortcuts, accounts, categories),
                        const SizedBox(height: AppSpacing.md),
                        const _Separator(label: 'O anota otro'),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ),
                  ),
                ),
              ] else
                const Spacer(),
              _AmountField(
                amount: _amount.value,
                direction: _direction,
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
                _FromLine(
                  accountName: accountName ?? 'Cuenta',
                  dateLabel: formatDayLabelEs(_date, now: DateTime.now()),
                  onTap: () => _openAccountDateSheet(accounts),
                ),
              ],
              if (showSaveAlso)
                _SaveAlsoRow(
                  value: _saveAsShortcut,
                  onChanged: (value) => setState(() => _saveAsShortcut = value),
                ),
              const SizedBox(height: AppSpacing.sm),
              _Keypad(onKey: _onKey),
              _SaveArea(
                enabled: canSave,
                saving: _saving,
                missingText: missingText,
                onSave: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(
    List<Shortcut> shortcuts,
    List<Account> accounts,
    List<Category> categories,
  ) {
    final showSeeAll = shortcuts.length > 6;
    final visible = showSeeAll ? shortcuts.take(5).toList() : shortcuts;
    return _ShortcutGrid(
      cards: [
        for (final shortcut in visible)
          _ShortcutCard(
            shortcut: shortcut,
            icon: _iconForShortcut(shortcut, categories),
            accountName: _accountNameFor(shortcut, accounts),
            justUsed: _justUsed.contains(shortcut.id),
            selected: _selectedShortcutId == shortcut.id,
            onTap: () => _onShortcutTap(shortcut),
            onLongPress: () => _openShortcutMenu(shortcut),
          ),
        if (showSeeAll)
          _VerTodosCard(count: shortcuts.length, onTap: _openSeeAll),
        _CreateShortcutCard(onTap: _openCreateShortcut),
      ],
    );
  }

  String? _resolveAccountId(List<Account> accounts) {
    final selected = _accountId;
    if (selected != null) {
      return selected;
    }
    final lastUsed = ref.read(lastUsedAccountIdProvider);
    if (lastUsed != null && accounts.any((account) => account.id == lastUsed)) {
      return lastUsed;
    }
    return accounts.isEmpty ? null : accounts.first.id;
  }

  /// Texto con lo que falta para poder guardar, o `null` si ya está todo.
  String? _missingText(String? accountId) {
    final missing = <String>[
      if (_amount.value == 0) 'el monto',
      if (accountId == null) 'la cuenta',
      if (_categoryId == null) 'la categoría',
    ];
    if (missing.isEmpty) {
      return null;
    }
    return 'Falta ${_joinPhrases(missing)}.';
  }

  void _onDirectionChanged(MovementDirection direction) {
    if (direction == _direction) {
      return;
    }
    setState(() {
      _direction = direction;
      _categoryId = null;
      _selectedShortcutId = null;
    });
  }

  Future<void> _onShortcutTap(Shortcut shortcut) async {
    // Un atajo de monto variable no anota nada por sí solo: solo deja listos
    // la categoría y la cuenta para escribir el monto.
    if (shortcut.amount == null) {
      _loadShortcutIntoForm(shortcut);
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
      final signed = shortcut.direction == MovementDirection.gasto
          ? '$_minusSign${formatCop(amount)}'
          : '+${formatCop(amount)}';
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

  /// Carga la categoría y la cuenta de un atajo en el formulario de abajo.
  void _loadShortcutIntoForm(Shortcut shortcut) {
    setState(() {
      _selectedShortcutId = shortcut.id;
      _categoryId = shortcut.categoryId;
      if (shortcut.accountId != null) {
        _accountId = shortcut.accountId;
      }
    });
  }

  /// Menú que sale al mantener presionado un atajo.
  Future<void> _openShortcutMenu(Shortcut shortcut) async {
    final categories = ref.read(categoriesProvider).value ?? const <Category>[];
    final accounts = ref.read(activeAccountsProvider);
    final categoryName = categories
        .where((category) => category.id == shortcut.categoryId)
        .map((category) => category.name)
        .firstOrNull;
    final action = await showModalBottomSheet<_ShortcutAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => _ShortcutMenuSheet(
        shortcut: shortcut,
        icon: _iconForShortcut(shortcut, categories),
        categoryName: categoryName,
        accountName: _accountNameFor(shortcut, accounts),
      ),
    );
    if (!mounted || action == null) {
      return;
    }
    switch (action) {
      case _ShortcutAction.edit:
        await _openCreateShortcut(shortcut: shortcut);
      case _ShortcutAction.anotherAmount:
        _loadShortcutIntoForm(shortcut);
        setState(() => _amount = const AmountInput());
      case _ShortcutAction.reorder:
        await _openReorderShortcuts();
      case _ShortcutAction.delete:
        await _confirmDeleteShortcut(shortcut);
    }
  }

  /// Abre la hoja "Nuevo atajo" (o "Editar atajo" si viene [shortcut]).
  Future<void> _openCreateShortcut({Shortcut? shortcut}) async {
    final categories = ref.read(categoriesByDirectionProvider(_direction));
    final accounts = ref.read(activeAccountsProvider);
    final existing = ref.read(shortcutsProvider).value ?? const <Shortcut>[];
    final taken = existing
        .where((item) => item.id != shortcut?.id)
        .map((item) => item.name.toLowerCase())
        .toList();
    final draft = await showModalBottomSheet<_ShortcutDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _ShortcutFormSheet(
        initial: shortcut,
        categories: categories,
        accounts: accounts,
        takenNames: taken,
      ),
    );
    if (!mounted || draft == null) {
      return;
    }
    final notifier = ref.read(shortcutsProvider.notifier);
    try {
      if (shortcut == null) {
        await notifier.create(
          name: draft.name,
          direction: _direction,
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
    final shortcuts = ref.read(shortcutsByDirectionProvider(_direction));
    final picked = await showModalBottomSheet<Shortcut>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _AllShortcutsSheet(
        shortcuts: shortcuts,
        categories: categories,
        accounts: accounts,
      ),
    );
    if (!mounted || picked == null) {
      return;
    }
    await _onShortcutTap(picked);
  }

  Future<void> _openCategorySheet() async {
    final categories = ref.read(categoriesByDirectionProvider(_direction));
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _CategorySheet(
        categories: categories,
        amount: _amount.value,
        direction: _direction,
      ),
    );
    if (!mounted || picked == null) {
      return;
    }
    if (picked == _newCategoryValue) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pronto podrás crear categorías aquí.')),
      );
      return;
    }
    setState(() => _categoryId = picked);
  }

  Future<void> _openAccountDateSheet(List<Account> accounts) async {
    final balances = ref.read(balanceByAccountProvider);
    final result = await showModalBottomSheet<_AccountDate>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _AccountDateSheet(
        accounts: accounts,
        balances: balances,
        accountId: _resolveAccountId(accounts),
        date: _date,
      ),
    );
    if (!mounted || result == null) {
      return;
    }
    setState(() {
      _accountId = result.accountId;
      _date = result.date;
    });
  }

  Future<void> _openReorderShortcuts() async {
    final shortcuts = ref.read(shortcutsByDirectionProvider(_direction));
    final ordered = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _ReorderSheet(
        shortcuts: shortcuts,
        categories: ref.read(categoriesProvider).value ?? const <Category>[],
      ),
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

  /// Abre la hoja para escribir la nota del movimiento que se está editando.
  Future<void> _openNoteSheet() async {
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _NoteSheet(initial: _noteController.text),
    );
    if (!mounted || note == null) {
      return;
    }
    setState(() => _noteController.text = note);
  }

  void _onKey(String key) {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _amount = key == _Keypad.backspaceKey
          ? _amount.backspace()
          : _amount.press(key);
    });
  }

  Future<void> _save() async {
    final accounts = ref.read(activeAccountsProvider);
    final accountId = _resolveAccountId(accounts);
    final categoryId = _categoryId;
    if (_amount.value == 0 || accountId == null || categoryId == null) {
      return;
    }
    setState(() => _saving = true);

    final controller = ref.read(transactionsProvider.notifier);
    final note = _noteController.text.trim();
    final shortcuts = ref.read(shortcutsProvider.notifier);
    final selectedShortcutId = _selectedShortcutId;
    final saveAsShortcut = _saveAsShortcut;
    try {
      final transaction = widget.transaction;
      if (transaction == null) {
        await controller.create(
          accountId: accountId,
          categoryId: categoryId,
          amount: _amount.value,
          direction: _direction,
          occurredAt: _date,
          note: note.isEmpty ? null : note,
        );
        if (saveAsShortcut) {
          // El nombre del atajo es la nota (el comercio) o la categoría.
          final categoryName = ref
              .read(categoriesProvider)
              .value
              ?.where((category) => category.id == categoryId)
              .map((category) => category.name)
              .firstOrNull;
          await shortcuts.create(
            name: note.isNotEmpty ? note : (categoryName ?? 'Atajo'),
            direction: _direction,
            amount: _amount.value,
            categoryId: categoryId,
            accountId: accountId,
          );
        } else if (selectedShortcutId != null) {
          // Se anotó desde un atajo (monto variable u "otro monto"): solo se
          // registra el uso. El movimiento ya se creó con el monto escrito.
          await shortcuts.registerUse(selectedShortcutId);
        }
      } else {
        await controller.updateTransaction(
          id: transaction.id,
          accountId: accountId,
          categoryId: categoryId,
          amount: _amount.value,
          direction: _direction,
          occurredAt: _date,
          merchant: transaction.merchant,
          note: note.isEmpty ? null : note,
        );
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Guardado')));
      Navigator.of(context).pop();
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(messageForError(error))));
    }
  }
}

/// Une frases en español: "a", "a y b", "a, b y c".
String _joinPhrases(List<String> parts) {
  if (parts.length == 1) {
    return parts.first;
  }
  final head = parts.sublist(0, parts.length - 1).join(', ');
  return '$head y ${parts.last}';
}

/// Encabezado de sección con el título y una ayuda a la derecha.
class _SectionHeader extends StatelessWidget {
  const new({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodySmall?.copyWith(
              color: tokens.colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Selector pequeño Gasto / Ingreso para la barra superior.
class _DirectionToggle extends StatelessWidget {
  const new({required this.direction, required this.onChanged});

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

/// Separador con un texto en el centro.
class _Separator extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: tokens.colors.divider)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: tokens.colors.textSecondary,
            ),
          ),
        ),
        Expanded(child: Container(height: 1, color: tokens.colors.divider)),
      ],
    );
  }
}

/// Cuadrícula de 2 columnas con las tarjetas de atajo.
class _ShortcutGrid extends StatelessWidget {
  const new({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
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
          SizedBox(height: _shortcutCardHeight, child: rows[i]),
        ],
      ],
    );
  }
}

/// Cuadro con un ícono sobre el tinte del color principal.
class _IconBox extends StatelessWidget {
  const new({required this.icon});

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
class _ShortcutCard extends StatelessWidget {
  const new({
    required this.shortcut,
    required this.icon,
    required this.accountName,
    required this.justUsed,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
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
                  _IconBox(icon: icon),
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
class _EmptyShortcuts extends StatelessWidget {
  const new({required this.onCreate});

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

/// Campo del monto con el botón de categoría a la derecha.
class _AmountField extends StatelessWidget {
  const new({
    required this.amount,
    required this.direction,
    required this.category,
    required this.onCategory,
  });

  final int amount;
  final MovementDirection direction;
  final Category? category;
  final VoidCallback onCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final isEmpty = amount == 0;
    final isExpense = direction == MovementDirection.gasto;
    final text = isEmpty
        ? formatCop(0)
        : isExpense
        ? '$_minusSign${formatCop(amount)}'
        : '+${formatCop(amount)}';
    final color = isEmpty
        ? tokens.colors.textSecondary
        : isExpense
        ? tokens.colors.textPrimary
        : tokens.colors.positive;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: tokens.colors.card,
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(color: tokens.accent, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: theme.textTheme.titleLarge?.fontFamily,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _CategoryChip(category: category, onTap: onCategory),
        ],
      ),
    );
  }
}

/// Botón "Categoría ▾" dentro del campo del monto.
class _CategoryChip extends StatelessWidget {
  const new({required this.category, required this.onTap});

  final Category? category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.badge);
    final current = category;
    final selected = current != null;
    final foreground = selected
        ? tokens.accentOnSurface
        : tokens.colors.textPrimary;
    return Material(
      color: selected ? tokens.accentTint : tokens.colors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 10),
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
              if (selected) ...[
                Icon(
                  iconForCategoryName(current.name),
                  size: 18,
                  color: foreground,
                ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 88),
                  child: Text(
                    current.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                ),
              ] else ...[
                Text(
                  'Categoría',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.expand_more,
                  size: 18,
                  color: tokens.colors.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Línea "desde Cuenta · Fecha" que abre la hoja de cuenta y fecha.
class _FromLine extends StatelessWidget {
  const new({
    required this.accountName,
    required this.dateLabel,
    required this.onTap,
  });

  final String accountName;
  final String dateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final base = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 14,
      color: tokens.colors.textSecondary,
    );
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 18,
                color: tokens.colors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'desde ', style: base),
                      TextSpan(
                        text: accountName,
                        style: base?.copyWith(
                          color: tokens.accentOnSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: ' · $dateLabel', style: base),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.expand_more,
                size: 18,
                color: tokens.colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Casilla "Guardar también como atajo".
class _SaveAlsoRow extends StatelessWidget {
  const new({required this.value, required this.onChanged});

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

/// Teclado 3x4 con teclas de 42 y 6 de separación.
class _Keypad extends StatelessWidget {
  const new({required this.onKey});

  /// Tecla que borra el último dígito.
  static const String backspaceKey = '⌫';

  static const double _keyHeight = 42;
  static const double _gap = 6;

  static const List<String> _keys = [
    '1', '2', '3', //
    '4', '5', '6', //
    '7', '8', '9', //
    '000', '0', backspaceKey,
  ];

  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _keyHeight * 4 + _gap * 3,
      child: Column(
        children: [
          for (var row = 0; row < 4; row++) ...[
            if (row > 0) const SizedBox(height: _gap),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var column = 0; column < 3; column++) ...[
                    if (column > 0) const SizedBox(width: _gap),
                    Expanded(
                      child: _KeyButton(
                        label: _keys[row * 3 + column],
                        onPressed: () => onKey(_keys[row * 3 + column]),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tecla del teclado. Al presionarla se encoge un poco y se tiñe.
class _KeyButton extends StatefulWidget {
  const new({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  State<_KeyButton> createState() => _KeyButtonState();
}

class _KeyButtonState extends State<_KeyButton> {
  static const Duration _duration = Duration(milliseconds: 90);

  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.button);
    final isBackspace = widget.label == _Keypad.backspaceKey;
    return AnimatedScale(
      scale: _pressed ? 0.96 : 1,
      duration: _duration,
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: _duration,
        decoration: BoxDecoration(
          color: _pressed ? tokens.accentTint : tokens.colors.card,
          borderRadius: radius,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            onTap: widget.onPressed,
            child: Center(
              child: isBackspace
                  ? Icon(
                      Icons.backspace_outlined,
                      color: tokens.colors.textPrimary,
                    )
                  : Text(
                      widget.label,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón "Guardar" ancho, con el detalle de lo que falta debajo.
class _SaveArea extends StatelessWidget {
  const new({
    required this.enabled,
    required this.saving,
    required this.missingText,
    required this.onSave,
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

/// Hoja con las opciones de un atajo (al mantenerlo presionado).
class _ShortcutMenuSheet extends StatelessWidget {
  const new({
    required this.shortcut,
    required this.icon,
    required this.categoryName,
    required this.accountName,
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
                  _IconBox(icon: icon),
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
              onTap: () => Navigator.of(context).pop(_ShortcutAction.edit),
            ),
            _MenuOption(
              icon: Icons.edit_note_outlined,
              label: 'Anotar con otro monto',
              onTap: () =>
                  Navigator.of(context).pop(_ShortcutAction.anotherAmount),
            ),
            _MenuOption(
              icon: Icons.swap_vert,
              label: 'Cambiar de lugar',
              onTap: () => Navigator.of(context).pop(_ShortcutAction.reorder),
            ),
            _MenuOption(
              icon: Icons.delete_outline,
              label: 'Eliminar atajo',
              danger: true,
              onTap: () => Navigator.of(context).pop(_ShortcutAction.delete),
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

/// Hoja con todos los atajos de una dirección.
class _AllShortcutsSheet extends StatelessWidget {
  const new({
    required this.shortcuts,
    required this.categories,
    required this.accounts,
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
                          height: _shortcutCardHeight,
                          child: _ShortcutCard(
                            shortcut: shortcut,
                            icon: _iconForShortcut(shortcut, categories),
                            accountName: _accountNameFor(shortcut, accounts),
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

/// Hoja "¿En qué fue?" con las categorías en una cuadrícula de 3 columnas.
class _CategorySheet extends StatelessWidget {
  const new({
    required this.categories,
    required this.amount,
    required this.direction,
  });

  final List<Category> categories;
  final int amount;
  final MovementDirection direction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final ordered = orderCategoriesForPicker(categories);
    final isExpense = direction == MovementDirection.gasto;
    final amountText = amount == 0
        ? formatCop(0)
        : isExpense
        ? '$_minusSign${formatCop(amount)}'
        : '+${formatCop(amount)}';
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
                      onTap: () => Navigator.of(context).pop(_newCategoryValue),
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

/// Hoja única con "¿De dónde salió?" y "¿Cuándo?".
class _AccountDateSheet extends StatefulWidget {
  const new({
    required this.accounts,
    required this.balances,
    required this.accountId,
    required this.date,
  });

  final List<Account> accounts;
  final Map<String, int> balances;
  final String? accountId;
  final DateTime date;

  @override
  State<_AccountDateSheet> createState() => _AccountDateSheetState();
}

class _AccountDateSheetState extends State<_AccountDateSheet> {
  late String? _accountId;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    _accountId = widget.accountId;
    _date = widget.date;
  }

  bool get _isToday => _sameDay(_date, DateTime.now());

  bool get _isYesterday =>
      _sameDay(_date, DateTime.now().subtract(const Duration(days: 1)));

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _selectToday() => setState(() => _date = DateTime.now());

  void _selectYesterday() =>
      setState(() => _date = DateTime.now().subtract(const Duration(days: 1)));

  Future<void> _pickOther() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now) ? now : _date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null) {
      return;
    }
    setState(
      () => _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        now.hour,
        now.minute,
      ),
    );
  }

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
            Text('¿De dónde salió?', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final account in widget.accounts)
                      _AccountOption(
                        account: account,
                        balance:
                            widget.balances[account.id] ??
                            account.openingBalance,
                        selected: account.id == _accountId,
                        onTap: () => setState(() => _accountId = account.id),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('¿Cuándo?', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                _Choice(label: 'Hoy', selected: _isToday, onTap: _selectToday),
                const SizedBox(width: AppSpacing.sm),
                _Choice(
                  label: 'Ayer',
                  selected: _isYesterday,
                  onTap: _selectYesterday,
                ),
                const SizedBox(width: AppSpacing.sm),
                _Choice(
                  label: 'Otro día',
                  selected: !_isToday && !_isYesterday,
                  onTap: _pickOther,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(formatLongDateEs(_date), style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context)
                      .pop((accountId: _accountId, date: _date)),
              child: const Text('Listo'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una cuenta dentro de la hoja de cuenta y fecha.
class _AccountOption extends StatelessWidget {
  const new({
    required this.account,
    required this.balance,
    required this.selected,
    required this.onTap,
  });

  final Account account;
  final int balance;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.badge);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: selected ? tokens.accentTint : tokens.colors.card,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? tokens.accent : tokens.colors.border,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    account.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? tokens.accentOnSurface
                          : tokens.colors.textPrimary,
                    ),
                  ),
                ),
                Text(formatCop(balance), style: theme.textTheme.bodySmall),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 20,
                  color: selected ? tokens.accent : tokens.colors.controlBorder,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lista reordenable para "Cambiar de lugar".
class _ReorderSheet extends StatefulWidget {
  const new({required this.shortcuts, required this.categories});

  final List<Shortcut> shortcuts;
  final List<Category> categories;

  @override
  State<_ReorderSheet> createState() => _ReorderSheetState();
}

class _ReorderSheetState extends State<_ReorderSheet> {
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
                          _IconBox(
                            icon: _iconForShortcut(shortcut, widget.categories),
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

/// Formulario para crear o editar un atajo.
class _ShortcutFormSheet extends StatefulWidget {
  const new({
    required this.initial,
    required this.categories,
    required this.accounts,
    required this.takenNames,
  });

  final Shortcut? initial;
  final List<Category> categories;
  final List<Account> accounts;
  final List<String> takenNames;

  @override
  State<_ShortcutFormSheet> createState() => _ShortcutFormSheetState();
}

class _ShortcutFormSheetState extends State<_ShortcutFormSheet> {
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late bool _variable;
  String? _categoryId;
  String? _accountId;
  String? _icon;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _name = TextEditingController(text: initial?.name ?? '');
    _amount = TextEditingController(text: initial?.amount?.toString() ?? '');
    _variable = initial != null && initial.amount == null;
    _categoryId = initial?.categoryId;
    _accountId = initial?.accountId;
    _icon = initial?.icon;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Ponle un nombre al atajo.');
      return;
    }
    if (widget.takenNames.contains(name.toLowerCase())) {
      setState(() => _error = 'Ya tienes un atajo con ese nombre.');
      return;
    }
    final amount = _variable ? null : int.tryParse(_amount.text.trim());
    if (!_variable && (amount == null || amount <= 0)) {
      setState(() => _error = 'Escribe el monto o marca "Variable".');
      return;
    }
    Navigator.of(context).pop(
      _ShortcutDraft(
        name: name,
        amount: amount,
        categoryId: _categoryId,
        accountId: _accountId,
        icon: _icon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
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
              Text(
                widget.initial == null ? 'Nuevo atajo' : 'Editar atajo',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _amount,
                      enabled: !_variable,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Monto'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _Choice(
                    label: 'Variable',
                    selected: _variable,
                    onTap: () => setState(() {
                      _variable = !_variable;
                      if (_variable) {
                        _amount.clear();
                      }
                    }),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel('Categoría'),
              const SizedBox(height: 6),
              _ChoiceWrap(
                children: [
                  for (final category in widget.categories)
                    _Choice(
                      label: category.name,
                      selected: category.id == _categoryId,
                      onTap: () => setState(() => _categoryId = category.id),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel('Cuenta'),
              const SizedBox(height: 6),
              _ChoiceWrap(
                children: [
                  for (final account in widget.accounts)
                    _Choice(
                      label: account.name,
                      selected: account.id == _accountId,
                      onTap: () => setState(() => _accountId = account.id),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel('Ícono'),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final entry in shortcutIconOptions.entries) ...[
                    if (entry.key != shortcutIconOptions.keys.first)
                      const SizedBox(width: AppSpacing.sm),
                    _IconChoice(
                      icon: entry.value,
                      selected: entry.key == _icon,
                      onTap: () => setState(() => _icon = entry.key),
                    ),
                  ],
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: _submit,
                child: const Text('Guardar atajo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rótulo pequeño de un campo del formulario de atajo.
class _FieldLabel extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text(
      text,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: tokens.colors.textSecondary),
    );
  }
}

/// Fila que se ajusta al ancho con las fichas de elección.
class _ChoiceWrap extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: children,
  );
}

/// Ficha de elección (categoría, cuenta, día o "Variable").
class _Choice extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onTap});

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

/// Un ícono elegible del formulario de atajo (cuadro de 44).
class _IconChoice extends StatelessWidget {
  const new({required this.icon, required this.selected, required this.onTap});

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.badge);
    return Material(
      color: selected ? tokens.accentTint : tokens.colors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? tokens.accent : tokens.colors.controlBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Icon(
            icon,
            size: 22,
            color: selected
                ? tokens.accentOnSurface
                : tokens.colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Hoja para escribir la nota de un movimiento.
class _NoteSheet extends StatefulWidget {
  const new({required this.initial});

  final String initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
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
              Text('Nota', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _controller,
                autofocus: true,
                minLines: 2,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: '¿Algo que recordar?',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(_controller.text),
                child: const Text('Listo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
