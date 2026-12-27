import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';

/// Teclado 3x4 con teclas de 42 y 6 de separación.
class AmountKeypad extends StatelessWidget {
  const new({required this.onKey, super.key});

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
    final isBackspace = widget.label == AmountKeypad.backspaceKey;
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
