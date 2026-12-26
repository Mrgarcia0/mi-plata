import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';

/// Se muestra cuando la app arranca sin las variables de Supabase.
///
/// En vez de fallar, explica cómo configurarlas.
class SupabaseMissingScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi plata')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off_outlined, size: 48, color: tokens.accent),
              const SizedBox(height: 16),
              Text(
                'Falta configurar Supabase',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'La app necesita la URL y la llave pública de tu proyecto. '
                'Crea un archivo env.json a partir de env.example.json y '
                'corre la app así:',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.accentTint,
                  borderRadius: BorderRadius.circular(AppRadius.field),
                ),
                child: Text(
                  'flutter run --dart-define-from-file=env.json',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
