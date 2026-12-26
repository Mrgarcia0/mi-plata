import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    final canSave = _amount.value > 0 && accountId != null && !_saving;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar movimiento' : 'Anotar')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                children: [
                  const _SectionLabel(text: 'Categoría'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Sin categoría'),
                        selected: _categoryId == null,
                        onSelected: (_) => setState(() => _categoryId = null),
                      ),
                      for (final category in categories)
                        ChoiceChip(
                          label: Text(category.name),
                          selected: _categoryId == category.id,
                          onSelected: (_) =>
                              setState(() => _categoryId = category.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _SectionLabel(text: 'Cuenta'),
                  if (accounts.isEmpty)
                    const Text('Primero crea una cuenta para poder anotar.')
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final account in accounts)
                          ChoiceChip(
                            label: Text(account.name),
                            selected: accountId == account.id,
                            onSelected: (_) =>
                                setState(() => _accountId = account.id),
                          ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  const _SectionLabel(text: 'Fecha'),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(formatDayLabelEs(_date, now: DateTime.now())),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _noteController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Nota (opcional)',
                    ),
                  ),
                ],
              ),
            ),
            _Keypad(onKey: _onKey),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                onPressed: canSave ? _save : null,
                child: Text(_saving ? 'Guardando…' : 'Guardar'),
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

class _AmountDisplay extends StatelessWidget {
  const new({required this.amount, required this.direction});

  final int amount;
  final MovementDirection direction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          Text(
            direction.label,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatCop(amount),
              style: Theme.of(context).textTheme.displaySmall
                  ?.copyWith(fontWeight: FontWeight.w700),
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
    return Padding(
      padding: const EdgeInsets.all(4),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        child: label == _Keypad.backspaceKey
            ? const Icon(Icons.backspace_outlined)
            : Text(label, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}
