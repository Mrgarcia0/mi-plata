import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/category_icons.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/choice.dart';

/// Datos que devuelve el formulario de atajo.
class ShortcutDraft {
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

/// Abre la hoja "Nuevo atajo" (o "Editar atajo") y devuelve los datos.
Future<ShortcutDraft?> showShortcutFormSheet(
  BuildContext context, {
  required Shortcut? initial,
  required List<Category> categories,
  required List<Account> accounts,
  required List<String> takenNames,
}) {
  return showModalBottomSheet<ShortcutDraft>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => ShortcutFormSheet(
      initial: initial,
      categories: categories,
      accounts: accounts,
      takenNames: takenNames,
    ),
  );
}

/// Formulario para crear o editar un atajo.
class ShortcutFormSheet extends StatefulWidget {
  const new({
    required this.initial,
    required this.categories,
    required this.accounts,
    required this.takenNames,
    super.key,
  });

  final Shortcut? initial;
  final List<Category> categories;
  final List<Account> accounts;
  final List<String> takenNames;

  @override
  State<ShortcutFormSheet> createState() => _ShortcutFormSheetState();
}

class _ShortcutFormSheetState extends State<ShortcutFormSheet> {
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
      ShortcutDraft(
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
                  Choice(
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
                    Choice(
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
                    Choice(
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
