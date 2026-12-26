import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/features/deteccion/application/deteccion_providers.dart';

/// Aviso de privacidad que se muestra antes de pedir el permiso de acceso a
/// las notificaciones.
class PrivacidadScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _activar(BuildContext context, WidgetRef ref) async {
    await ref.read(notificationCaptureServiceProvider).openPermissionSettings();
    // Al volver de los ajustes de Android, la pantalla de estado vuelve a
    // revisar el permiso (escucha el ciclo de vida de la app).
    if (context.mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;

    return Scaffold(
      appBar: AppBar(title: const Text('Detección automática')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          12,
          AppSpacing.screen,
          24,
        ),
        children: [
          Text('Antes de empezar', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Queremos contarte con claridad qué hace y qué no hace esta '
            'función.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: tokens.colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Point(
                    icon: Icons.check_circle_outline,
                    iconColor: tokens.accentOnSurface,
                    title: 'Qué hace',
                    text:
                        'Mi plata leerá las notificaciones SOLO de las apps '
                        'de bancos y billeteras que tú elijas, para detectar '
                        'tus gastos e ingresos.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _Point(
                    icon: Icons.block_outlined,
                    iconColor: tokens.colors.textSecondary,
                    title: 'Qué NO hace',
                    text:
                        'No lee las notificaciones de otras apps. No envía '
                        'su contenido a internet en esta versión. Puedes '
                        'desactivarlo cuando quieras.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => _activar(context, ref),
              child: const Text('Activar'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => context.pop(),
              child: const Text('Ahora no'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Un punto del aviso: ícono, título y texto.
class _Point extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.text,
    required this.iconColor,
  });

  final IconData icon;
  final String title;
  final String text;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(text, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
