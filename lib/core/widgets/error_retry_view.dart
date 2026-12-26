import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/core/errors/data_exception.dart';

/// Muestra el error de una consulta con un botón para volver a intentar.
class ErrorRetryView extends StatelessWidget {
  const new({required this.error, required this.onRetry, super.key});

  /// El error que devolvió el proveedor.
  final Object error;

  /// Qué hacer al tocar "Reintentar".
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(messageForError(error), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
