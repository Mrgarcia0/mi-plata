import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/app/theme/app_accent.dart';
import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_theme.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/app/theme/theme_providers.dart';
import 'package:mi_plata/app/widgets/app_badge.dart';
import 'package:mi_plata/features/auth/application/auth_providers.dart';

/// Pantalla de ajustes: color favorito, modo de tema y la cuenta.
class MiAppScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que quieres salir de tu cuenta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await ref.read(authRepositoryProvider).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(appThemeProvider);
    final session = ref.watch(sessionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mi app')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          12,
          AppSpacing.screen,
          24,
        ),
        children: [
          const _PreviewCard(),
          const SizedBox(height: AppSpacing.md),
          _Section(
            title: 'Color favorito',
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final option in accentPalette)
                  _ColorDot(
                    option: option,
                    selected: option.hex == theme.accentHex,
                    onTap: () => ref
                        .read(appThemeProvider.notifier)
                        .setAccentHex(option.hex),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _Section(
            title: 'Modo',
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.light, label: Text('Claro')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Oscuro')),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('Automático'),
                ),
              ],
              selected: {theme.themeMode},
              onSelectionChanged: (selection) {
                ref
                    .read(appThemeProvider.notifier)
                    .setThemeMode(selection.first);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _Section(
            title: 'Cuenta',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.account_balance_wallet_outlined),
                    title: const Text('Mis cuentas'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.cuentas),
                  ),
                ),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  session.email ?? '',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _signOut(context, ref),
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar sesión'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _Section(
            title: 'Detección automática',
            child: Material(
              type: MaterialType.transparency,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.notifications_active_outlined),
                title: const Text('Detección automática (beta)'),
                subtitle: const Text(
                  'Lee las notificaciones de tus bancos para detectar gastos '
                  'e ingresos.',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.deteccion),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta de vista previa: cómo se ve el color principal con la app.
class _PreviewCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tokens.colors.card,
        borderRadius: BorderRadius.circular(AppRadius.section),
        border: Border.all(color: tokens.colors.border),
      ),
      child: Row(
        children: [
          const AppBadge(size: 56),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(appName, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Así se ve tu color en la app.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Sección en una tarjeta de radio 18 con padding de 16.
class _Section extends StatelessWidget {
  const new({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tokens.colors.card,
        borderRadius: BorderRadius.circular(AppRadius.section),
        border: Border.all(color: tokens.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// Círculo de color de la paleta, con anillo cuando está elegido.
class _ColorDot extends StatelessWidget {
  const new({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AccentOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      label: option.name,
      selected: selected,
      button: true,
      child: Tooltip(
        message: option.name,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: AppSizes.tapTarget,
            height: AppSizes.tapTarget,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? tokens.colors.textPrimary
                    : Colors.transparent,
                width: 3,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: option.color,
                border: Border.all(color: tokens.colors.controlBorder),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
