import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/widgets/error_retry_view.dart';
import 'package:mi_plata/features/deteccion/application/deteccion_providers.dart';
import 'package:mi_plata/features/deteccion/application/detection_providers.dart';
import 'package:mi_plata/features/deteccion/domain/installed_app.dart';
import 'package:mi_plata/features/deteccion/presentation/app_accounts_section.dart';

/// Estado del permiso y elección de las apps que se leen.
class DeteccionScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DeteccionScreen> createState() => _DeteccionScreenState();
}

class _DeteccionScreenState extends ConsumerState<DeteccionScreen>
    with WidgetsBindingObserver {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Al volver de los ajustes de Android se revisa el permiso otra vez.
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(notificationPermissionProvider.notifier).refresh());
    }
  }

  @override
  Widget build(BuildContext context) {
    final permission = ref.watch(notificationPermissionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Detección automática')),
      body: permission.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorRetryView(
          error: error,
          onRetry: () => ref.invalidate(notificationPermissionProvider),
        ),
        data: (granted) =>
            granted ? _buildAllowedApps() : _buildMissingPermission(),
      ),
    );
  }

  Widget _buildMissingPermission() {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        12,
        AppSpacing.screen,
        24,
      ),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Icon(
                  Icons.notifications_off_outlined,
                  size: 56,
                  color: tokens.accentOnSurface,
                ),
                const SizedBox(height: 12),
                Text(
                  'Falta dar el permiso',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Para leer las notificaciones de tus bancos, dale permiso a '
                  'Mi plata en los ajustes de Android.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () =>
                        context.push(AppRoutes.deteccionPrivacidad),
                    child: const Text('Dar permiso'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _capturedCard(),
      ],
    );
  }

  Widget _buildAllowedApps() {
    final appsAsync = ref.watch(launchableAppsProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        12,
        AppSpacing.screen,
        24,
      ),
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Buscar app',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        appsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => ErrorRetryView(
            error: error,
            onRetry: () => ref.invalidate(launchableAppsProvider),
          ),
          data: _buildAppList,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppAccountsSection(onAssigned: _runDetection),
        const SizedBox(height: AppSpacing.md),
        _capturedCard(),
      ],
    );
  }

  /// Vuelve a correr el procesador (por ejemplo, después de asignar una cuenta
  /// a una app).
  void _runDetection() {
    unawaited(ref.read(detectionRunnerProvider).run());
  }

  Widget _buildAppList(List<InstalledApp> apps) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final allowed =
        ref.watch(allowedPackagesProvider).value ?? const <String>{};

    final query = _searchController.text.trim().toLowerCase();
    final filtered = apps
        .where(
          (app) => query.isEmpty || app.label.toLowerCase().contains(query),
        )
        .toList();
    int byLabel(InstalledApp a, InstalledApp b) =>
        a.label.toLowerCase().compareTo(b.label.toLowerCase());
    // Arriba las elegidas, y dentro de cada grupo por nombre.
    final selected =
        filtered.where((app) => allowed.contains(app.packageName)).toList()
          ..sort(byLabel);
    final rest =
        filtered.where((app) => !allowed.contains(app.packageName)).toList()
          ..sort(byLabel);
    final ordered = [...selected, ...rest];

    if (ordered.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'No encontramos apps con ese nombre.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: tokens.colors.textSecondary,
          ),
        ),
      );
    }

    return Card(
      child: Column(
        children: [
          for (var i = 0; i < ordered.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            SwitchListTile(
              value: allowed.contains(ordered[i].packageName),
              onChanged: (value) => ref
                  .read(allowedPackagesProvider.notifier)
                  .toggle(ordered[i].packageName, allowed: value),
              title: Text(ordered[i].label),
            ),
          ],
        ],
      ),
    );
  }

  Widget _capturedCard() {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.inbox_outlined),
        title: const Text('Notificaciones capturadas'),
        subtitle: const Text('Mira los ejemplos que se han guardado.'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.deteccionCapturadas),
      ),
    );
  }
}
