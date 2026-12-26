import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/utils/dates.dart';
import 'package:mi_plata/core/widgets/error_retry_view.dart';
import 'package:mi_plata/features/deteccion/application/deteccion_providers.dart';
import 'package:mi_plata/features/deteccion/domain/captured_export.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';

/// Lista de notificaciones capturadas, para revisar ejemplos reales.
class CapturadasScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CapturadasScreen> createState() => _CapturadasScreenState();
}

class _CapturadasScreenState extends ConsumerState<CapturadasScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Al volver a la app se refresca la lista.
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(capturedNotificationsProvider.notifier).refresh());
    }
  }

  Future<void> _refresh() async {
    await ref.read(capturedNotificationsProvider.notifier).refresh();
  }

  void _copy(String text, String message) {
    unawaited(Clipboard.setData(ClipboardData(text: text)));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Borrar todo'),
        content: const Text(
          '¿Seguro que quieres borrar todas las notificaciones capturadas? '
          'Esto no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Borrar todo'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await ref.read(capturedNotificationsProvider.notifier).clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final captured = ref.watch(capturedNotificationsProvider);
    final entries = captured.value ?? const <CapturedNotification>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones capturadas')),
      body: captured.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorRetryView(
          error: error,
          onRetry: () => ref.invalidate(capturedNotificationsProvider),
        ),
        data: (entries) => RefreshIndicator(
          onRefresh: _refresh,
          child: entries.isEmpty ? _emptyState() : _list(entries),
        ),
      ),
      bottomNavigationBar: entries.isEmpty ? null : _actions(entries),
    );
  }

  Widget _emptyState() {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: constraints.maxHeight * 0.15),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 56,
                  color: tokens.accentOnSurface,
                ),
                const SizedBox(height: 12),
                Text(
                  'Todavía no hay notificaciones. Cuando te llegue una de las '
                  'apps elegidas, aparecerá aquí.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tokens.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(List<CapturedNotification> entries) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        12,
        AppSpacing.screen,
        24,
      ),
      itemCount: entries.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return _CapturedCard(
          entry: entry,
          onCopy: () =>
              _copy(buildCapturedCopyText([entry]), 'Notificación copiada'),
        );
      },
    );
  }

  Widget _actions(List<CapturedNotification> entries) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          8,
          AppSpacing.screen,
          12,
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _copy(
                  buildCapturedCopyText(entries),
                  'Copiadas ${entries.length} notificaciones',
                ),
                icon: const Icon(Icons.copy_all_outlined),
                label: const Text('Copiar todas'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _clearAll,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Borrar todo'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una notificación capturada: app, fecha y hora, título y texto completo.
class _CapturedCard extends StatelessWidget {
  const new({required this.entry, required this.onCopy});

  final CapturedNotification entry;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final date = entry.capturedAt.toLocal();
    final title = entry.title;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.appLabel,
                    style: theme.textTheme.titleSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'Copiar',
                  visualDensity: VisualDensity.compact,
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_outlined, size: 20),
                ),
              ],
            ),
            Text(
              '${formatLongDateEs(date)} · ${formatTimeHm(date)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: tokens.colors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            if (title != null && title.isNotEmpty) ...[
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
            ],
            Text(entry.fullText, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
