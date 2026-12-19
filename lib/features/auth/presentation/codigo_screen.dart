import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/features/auth/application/auth_providers.dart';
import 'package:mi_plata/features/auth/domain/auth_messages.dart';
import 'package:mi_plata/features/auth/domain/auth_validators.dart';

/// Pantalla "Código": se escribe el código de 6 dígitos que llegó al correo.
class CodigoScreen extends ConsumerStatefulWidget {
  const new({required this.email, super.key});

  /// Correo al que se le envió el código.
  final String email;

  @override
  ConsumerState<CodigoScreen> createState() => _CodigoScreenState();
}

class _CodigoScreenState extends ConsumerState<CodigoScreen> {
  static const _waitSeconds = 60;

  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _waitSeconds;
  bool _verifying = false;
  bool _resending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  Future<void> _verify() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _verifying = true;
      _error = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .verifyCode(email: widget.email, code: _codeController.text.trim());
      // Al detectar la sesión, el router redirige solo a las pestañas.
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = AuthMessages.describe(error));
    } finally {
      if (mounted) {
        setState(() => _verifying = false);
      }
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
    });

    try {
      await ref.read(authRepositoryProvider).sendCode(widget.email);
      if (!mounted) {
        return;
      }
      setState(() => _secondsLeft = _waitSeconds);
      _startCountdown();
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = AuthMessages.describe(error));
    } finally {
      if (mounted) {
        setState(() => _resending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canResend = _secondsLeft == 0 && !_resending;

    return Scaffold(
      appBar: AppBar(title: const Text('Código')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Revisa tu correo', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Te enviamos un código de 6 dígitos a ${widget.email}.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofocus: true,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: const InputDecoration(
                  labelText: 'Código',
                  hintText: '123456',
                  counterText: '',
                  border: OutlineInputBorder(),
                ),
                maxLength: 6,
                validator: AuthValidators.code,
                onFieldSubmitted: (_) => _verify(),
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
              onPressed: _verifying ? null : _verify,
              child: _verifying
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Entrar'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: canResend ? _resend : null,
              child: Text(
                _secondsLeft > 0
                    ? 'Reenviar en $_secondsLeft s'
                    : 'Reenviar código',
              ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.entrar),
              child: const Text('Cambiar correo'),
            ),
          ],
        ),
      ),
    );
  }
}
