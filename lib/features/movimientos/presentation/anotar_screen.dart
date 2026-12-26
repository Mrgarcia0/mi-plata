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
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/amount_input.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';

/// Signo menos tipográfico (U+2212) que va delante de un gasto.
const String _minusSign = '\u2212';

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

/// Registro rápido de un gasto o un ingreso.
///
/// El mismo formulario sirve para editar un movimiento existente.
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
    final accounts = ref.watch(activeAccountsProvider);
    final categories = ref.watch(categoriesByDirectionProvider(_direction));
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

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 48,
        title: Text(
          _isEditing ? 'Editar' : 'Anotar',
          style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                0,
              ),
              child: Center(
                child: SegmentedButton<MovementDirection>(
                  segments: const [
                    ButtonSegment(
                      value: MovementDirection.gasto,
                      label: Text('Gasto'),
                    ),
                    ButtonSegment(
                      value: MovementDirection.ingreso,
                      label: Text('Ingreso'),
                    ),
                  ],
                  selected: {_direction},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _direction = selection.first;
                      _categoryId = null;
                    });
                  },
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: _AmountDisplay(
                  amount: _amount.value,
                  direction: _direction,
                  categoryName: selectedCategory?.name,
                ),
              ),
            ),
            _CategoryRow(
              categories: orderCategoriesForPicker(categories),
              selectedId: _categoryId,
              onSelected: (id) => setState(() => _categoryId = id),
              onCreate: _showComingSoon,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
                vertical: AppSpacing.sm,
              ),
              child: _ControlsRow(
                accountLabel: accountName ?? 'Cuenta',
                dateLabel: formatDayLabelEs(_date, now: DateTime.now()),
                hasNote: _noteController.text.trim().isNotEmpty,
                onAccount: () => _pickAccount(accounts),
                onDate: _pickDate,
                onNote: _editNote,
              ),
            ),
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

  void _showComingSoon() {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Pronto')));
  }

  void _onKey(String key) {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _amount = key == _Keypad.backspaceKey
          ? _amount.backspace()
          : _amount.press(key);
    });
  }

  Future<void> _pickAccount(List<Account> accounts) async {
    if (accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero crea una cuenta para anotar.')),
      );
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final account in accounts)
              ListTile(
                title: Text(account.name),
                trailing: account.id == _resolveAccountId(accounts)
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.of(context).pop(account.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null) {
      return;
    }
    setState(() => _accountId = picked);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // No se puede anotar un movimiento con fecha futura.
    final initial = _date.isAfter(today) ? today : _date;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 5),
      lastDate: today,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _date = picked);
  }

  Future<void> _editNote() async {
    final controller = TextEditingController(text: _noteController.text);
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Nota', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: controller,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(hintText: 'Ej.: Almuerzo'),
                  onSubmitted: (value) => Navigator.of(context).pop(value),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(controller.text),
                  child: const Text('Listo'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    controller.dispose();
    if (!mounted || note == null) {
      return;
    }
    setState(() => _noteController.text = note.trim());
  }

  Future<void> _save() async {
    final accountId = _resolveAccountId(ref.read(activeAccountsProvider));
    final categoryId = _categoryId;
    if (_amount.value == 0 || accountId == null || categoryId == null) {
      return;
    }
    setState(() => _saving = true);

    final controller = ref.read(transactionsProvider.notifier);
    final note = _noteController.text.trim();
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

/// Fila de categorías en fichas de una sola línea con scroll lateral.
///
/// Arranca alineada con el margen de la pantalla y, al desplazarse, el
/// contenido puede llegar hasta el borde.
class _CategoryRow extends StatelessWidget {
  const new({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    required this.onCreate,
  });

  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.chip,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: AppSpacing.screen),
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (index == categories.length) {
            return _Pill(
              label: '+ Nueva',
              icon: Icons.add,
              selected: false,
              onTap: onCreate,
            );
          }
          final category = categories[index];
          return _Pill(
            label: category.name,
            icon: iconForCategoryName(category.name),
            selected: category.id == selectedId,
            onTap: () => onSelected(category.id),
          );
        },
      ),
    );
  }
}

/// Ficha en forma de píldora para elegir la categoría.
class _Pill extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.pill);
    final contentColor = selected
        ? tokens.accentOnSurface
        : tokens.colors.textPrimary;
    return Material(
      color: selected ? tokens.accentTint : tokens.colors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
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
              Icon(
                icon,
                size: 18,
                color: selected
                    ? tokens.accentOnSurface
                    : tokens.colors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: contentColor,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fila de tres controles: cuenta, fecha y nota.
class _ControlsRow extends StatelessWidget {
  const new({
    required this.accountLabel,
    required this.dateLabel,
    required this.hasNote,
    required this.onAccount,
    required this.onDate,
    required this.onNote,
  });

  final String accountLabel;
  final String dateLabel;
  final bool hasNote;
  final VoidCallback onAccount;
  final VoidCallback onDate;
  final VoidCallback onNote;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.tapTarget,
      child: Row(
        children: [
          Expanded(
            child: _FieldButton(
              icon: Icons.account_balance_wallet_outlined,
              label: accountLabel,
              onTap: onAccount,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _FieldButton(
              icon: Icons.calendar_today_outlined,
              label: dateLabel,
              onTap: onDate,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _NoteButton(hasNote: hasNote, onTap: onNote),
        ],
      ),
    );
  }
}

/// Campo tocable que abre un selector (la cuenta o la fecha).
class _FieldButton extends StatelessWidget {
  const new({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.field);
    return Material(
      color: tokens.colors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: tokens.colors.controlBorder),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: tokens.colors.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botón cuadrado con lápiz para escribir la nota del movimiento.
class _NoteButton extends StatelessWidget {
  const new({required this.hasNote, required this.onTap});

  final bool hasNote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.field);
    return Tooltip(
      message: 'Nota',
      child: Material(
        color: hasNote ? tokens.accentTint : tokens.colors.card,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            width: AppSizes.tapTarget,
            height: AppSizes.tapTarget,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: hasNote ? tokens.accent : tokens.colors.controlBorder,
              ),
            ),
            child: Icon(
              Icons.edit_note_outlined,
              color: hasNote
                  ? tokens.accentOnSurface
                  : tokens.colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Pregunta, monto grande y la categoría elegida, centrados.
class _AmountDisplay extends StatelessWidget {
  const new({required this.amount, required this.direction, this.categoryName});

  final int amount;
  final MovementDirection direction;
  final String? categoryName;

  String get _question => switch (direction) {
    MovementDirection.gasto => '¿Cuánto gastaste?',
    MovementDirection.ingreso => '¿Cuánto te entró?',
  };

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
    final category = categoryName;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screen,
        vertical: AppSpacing.sm,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _question,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              text,
              style: TextStyle(
                fontFamily: theme.textTheme.displaySmall?.fontFamily,
                fontSize: 48,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.02 * 48,
                color: color,
              ),
            ),
            if (category != null) ...[
              const SizedBox(height: 2),
              Text(
                'en $category',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: tokens.colors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Teclado 3x4 con teclas de 52 y 8 de separación, al mismo margen que el
/// resto de la pantalla.
class _Keypad extends StatelessWidget {
  const new({required this.onKey});

  /// Tecla que borra el último dígito.
  static const String backspaceKey = '⌫';

  static const double _keyHeight = 52;
  static const double _gap = AppSpacing.sm;

  static const List<String> _keys = [
    '1', '2', '3', //
    '4', '5', '6', //
    '7', '8', '9', //
    '000', '0', backspaceKey,
  ];

  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      child: SizedBox(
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
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: enabled ? onSave : null,
            child: Text(saving ? 'Guardando…' : 'Guardar'),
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
