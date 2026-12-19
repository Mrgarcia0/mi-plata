import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/features/auth/application/auth_providers.dart';
import 'package:mi_plata/features/auth/domain/auth_messages.dart';
import 'package:mi_plata/features/auth/domain/auth_validators.dart';

/// Pantalla "Entrar": se escribe el correo y se pide el código.
class EntrarScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<EntrarScreen> createState() => _EntrarScreenState();
}

class _EntrarScreenState extends ConsumerState<EntrarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    final email = _emailController.text.trim();
    try {
      await ref.read(authRepositoryProvider).sendCode(email);
      if (!mounted) {
        return;
      }
      await context.push(AppRoutes.codigo, extra: email);
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = AuthMessages.describe(error));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Entrar')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Entra con tu correo', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Te enviamos un código de 6 dígitos. Sin contraseñas.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Correo',
                  hintText: 'tucorreo@ejemplo.com',
                  border: OutlineInputBorder(),
                ),
                validator: AuthValidators.email,
                onFieldSubmitted: (_) => _sendCode(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                _error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _sending ? null : _sendCode,
              child: _sending
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Enviarme el código'),
            ),
          ],
        ),
      ),
    );
  }
}
