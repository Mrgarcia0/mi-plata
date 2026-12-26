import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/core/utils/dates.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/amount_input.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';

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
    final accounts = ref.watch(activeAccountsProvider);
    final categories = ref.watch(categoriesByDirectionProvider(_direction));
    final accountId = _resolveAccountId(accounts);
    final accountName = accounts
        .where((account) => account.id == accountId)
        .map((account) => account.name)
        .firstOrNull;
    final canSave = _amount.value > 0 && accountId != null && !_saving;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar movimiento' : 'Anotar')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                8,
                AppSpacing.screen,
                0,
              ),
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
            _AmountDisplay(amount: _amount.value, direction: _direction),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  8,
                  AppSpacing.screen,
                  8,
                ),
                children: [
                  const _SectionLabel(text: 'Categoría'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Pill(
                        label: 'Sin categoría',
                        selected: _categoryId == null,
                        onTap: () => setState(() => _categoryId = null),
                      ),
                      for (final category in categories)
                        _Pill(
                          label: category.name,
                          selected: _categoryId == category.id,
                          onTap: () =>
                              setState(() => _categoryId = category.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (accounts.isEmpty)
                    Text(
                      'Primero crea una cuenta para poder anotar.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: _FieldButton(
                            icon: Icons.account_balance_wallet_outlined,
                            label: accountName ?? 'Cuenta',
                            onTap: () => _pickAccount(accounts),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _FieldButton(
                            icon: Icons.calendar_today_outlined,
                            label: formatDayLabelEs(_date, now: DateTime.now()),
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _NoteButton(
                          hasNote: _noteController.text.trim().isNotEmpty,
                          onTap: _editNote,
                        ),
                      ],
                    ),
                ],
              ),
            ),
            _Keypad(onKey: _onKey),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                8,
                AppSpacing.screen,
                12,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: canSave ? _save : null,
                  child: Text(_saving ? 'Guardando…' : 'Guardar'),
                ),
              ),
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

  void _onKey(String key) {
    setState(() {
      _amount = key == _Keypad.backspaceKey
          ? _amount.backspace()
          : _amount.press(key);
    });
  }

  Future<void> _pickAccount(List<Account> accounts) async {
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
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _date = picked);
  }

  Future<void> _editNote() async {
    final controller = TextEditingController(text: _noteController.text);
    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nota'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Ej.: Almuerzo'),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Listo'),
          ),
        ],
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
    if (_amount.value == 0 || accountId == null) {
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
          categoryId: _categoryId,
          amount: _amount.value,
          direction: _direction,
          occurredAt: _date,
          note: note.isEmpty ? null : note,
        );
      } else {
        await controller.updateTransaction(
          id: transaction.id,
          accountId: accountId,
          categoryId: _categoryId,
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

class _SectionLabel extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

/// Ficha en forma de píldora para elegir categoría o cuenta.
class _Pill extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.pill);
    return Material(
      color: selected ? tokens.accentTint : tokens.colors.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: AppSizes.chip,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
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
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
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
          height: AppSizes.tapTarget,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: tokens.colors.controlBorder),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: tokens.colors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botón cuadrado de 44 para escribir la nota del movimiento.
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

class _AmountDisplay extends StatelessWidget {
  const new({required this.amount, required this.direction});

  final int amount;
  final MovementDirection direction;

  String get _question => switch (direction) {
    MovementDirection.gasto => '¿Cuánto gastaste?',
    MovementDirection.ingreso => '¿Cuánto te entró?',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screen,
        vertical: 12,
      ),
      child: Column(
        children: [
          Text(
            _question,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatCop(amount),
              style: TextStyle(
                fontFamily: theme.textTheme.displaySmall?.fontFamily,
                fontSize: 48,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.02 * 48,
                color: tokens.colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const new({required this.onKey});

  /// Tecla que borra el último dígito.
  static const String backspaceKey = '⌫';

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
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          for (var row = 0; row < 4; row++)
            Row(
              children: [
                for (var column = 0; column < 3; column++)
                  Expanded(
                    child: _KeyButton(
                      label: _keys[row * 3 + column],
                      onPressed: () => onKey(_keys[row * 3 + column]),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const new({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.button);
    final isBackspace = label == _Keypad.backspaceKey;
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: tokens.colors.card,
        borderRadius: radius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: SizedBox(
            height: AppSizes.key,
            child: Center(
              child: isBackspace
                  ? Icon(
                      Icons.backspace_outlined,
                      color: tokens.colors.textPrimary,
                    )
                  : Text(
                      label,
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
