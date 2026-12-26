import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';

/// Formulario para crear o editar una cuenta.
class CuentaFormScreen extends ConsumerStatefulWidget {
  const new({this.account, super.key});

  /// Cuenta a editar. Si es `null`, se está creando una nueva.
  final Account? account;

  @override
  ConsumerState<CuentaFormScreen> createState() => _CuentaFormScreenState();
}

class _CuentaFormScreenState extends ConsumerState<CuentaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _institutionController;
  late final TextEditingController _last4Controller;
  late final TextEditingController _balanceController;
  late AccountKind _kind;
  bool _saving = false;

  bool get _isEditing => widget.account != null;

  @override
  void initState() {
    super.initState();
    final account = widget.account;
    _nameController = TextEditingController(text: account?.name ?? '');
    _institutionController = TextEditingController(
      text: account?.institution ?? '',
    );
    _last4Controller = TextEditingController(text: account?.last4 ?? '');
    _balanceController = TextEditingController(
      text: (account?.openingBalance ?? 0).toString(),
    );
    _kind = account?.kind ?? AccountKind.efectivo;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    _last4Controller.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar cuenta' : 'Nueva cuenta'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                hintText: 'Ej.: Ahorros del banco',
              ),
              validator: _requiredName,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<AccountKind>(
              initialValue: _kind,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: [
                for (final kind in AccountKind.values)
                  DropdownMenuItem(value: kind, child: Text(kind.label)),
              ],
              onChanged: (kind) {
                if (kind != null) {
                  setState(() => _kind = kind);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _institutionController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Banco (opcional)'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _last4Controller,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(
                labelText: 'Últimos 4 dígitos (opcional)',
                counterText: '',
              ),
              validator: _validateLast4,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _balanceController,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              decoration: const InputDecoration(
                labelText: 'Saldo inicial',
                prefixText: r'$ ',
              ),
              validator: _validateBalance,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Guardando…' : 'Guardar'),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _saving ? null : _archive,
                icon: const Icon(Icons.archive_outlined),
                label: const Text('Archivar cuenta'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String? _requiredName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Escribe un nombre';
    }
    return null;
  }

  String? _validateLast4(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return null;
    }
    if (!RegExp(r'^\d{4}$').hasMatch(text)) {
      return 'Deben ser exactamente 4 números';
    }
    return null;
  }

  String? _validateBalance(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return null;
    }
    if (_parseAmount(text) == null) {
      return 'Escribe un número';
    }
    return null;
  }

  int? _parseAmount(String text) {
    final normalized = text.startsWith('-') ? text.substring(1) : text;
    if (normalized.isEmpty || int.tryParse(normalized) == null) {
      return null;
    }
    return int.tryParse(text);
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    setState(() => _saving = true);

    final name = _nameController.text.trim();
    final institution = _institutionController.text.trim();
    final last4 = _last4Controller.text.trim();
    final balance = _parseAmount(_balanceController.text.trim()) ?? 0;
    final controller = ref.read(accountsProvider.notifier);

    try {
      final account = widget.account;
      if (account == null) {
        await controller.create(
          name: name,
          kind: _kind,
          institution: institution.isEmpty ? null : institution,
          last4: last4.isEmpty ? null : last4,
          openingBalance: balance,
        );
      } else {
        await controller.updateAccount(
          id: account.id,
          name: name,
          kind: _kind,
          institution: institution.isEmpty ? null : institution,
          last4: last4.isEmpty ? null : last4,
          openingBalance: balance,
        );
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Cuenta guardada')));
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

  Future<void> _archive() async {
    final account = widget.account;
    if (account == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archivar cuenta'),
        content: const Text(
          'La cuenta dejará de aparecer al anotar, pero sus movimientos '
          'se conservan. ¿Quieres archivarla?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Archivar'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(accountsProvider.notifier).archive(account.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Cuenta archivada')));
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
