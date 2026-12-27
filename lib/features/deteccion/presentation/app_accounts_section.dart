import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/deteccion/application/deteccion_providers.dart';
import 'package:mi_plata/features/deteccion/application/detection_providers.dart';
import 'package:mi_plata/features/deteccion/domain/installed_app.dart';

/// La sección "¿A qué cuenta va cada app?": una fila por cada app elegida, con
/// el selector de la cuenta que alimenta.
class AppAccountsSection extends ConsumerWidget {
  const new({required this.onAssigned, super.key});

  /// Se llama cuando se asigna o quita una cuenta, para volver a correr el
  /// procesador.
  final VoidCallback onAssigned;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final allowed =
        ref.watch(allowedPackagesProvider).value ?? const <String>{};
    if (allowed.isEmpty) {
      return const SizedBox.shrink();
    }
    final apps =
        ref.watch(launchableAppsProvider).value ?? const <InstalledApp>[];
    final accounts = ref.watch(activeAccountsProvider);
    final waiting = ref.watch(waitingByAppProvider);
    final labels = {for (final app in apps) app.packageName: app.label};
    final ordered = allowed.toList()
      ..sort(
        (a, b) => (labels[a] ?? a).toLowerCase().compareTo(
          (labels[b] ?? b).toLowerCase(),
        ),
      );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('¿A qué cuenta va cada app?', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < ordered.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                _AppAccountRow(
                  packageName: ordered[i],
                  label: labels[ordered[i]] ?? ordered[i],
                  accounts: accounts,
                  waiting: waiting[ordered[i]] ?? 0,
                  onAssigned: onAssigned,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Una app elegida, con su cuenta asignada y cuántos movimientos esperan.
class _AppAccountRow extends ConsumerWidget {
  const new({
    required this.packageName,
    required this.label,
    required this.accounts,
    required this.waiting,
    required this.onAssigned,
  });

  final String packageName;
  final String label;
  final List<Account> accounts;
  final int waiting;
  final VoidCallback onAssigned;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final assigned = accounts
        .where((account) => account.notificationPackage == packageName)
        .toList();
    final accountText = assigned.isEmpty
        ? 'Elegir cuenta'
        : assigned.map((account) => account.name).join(', ');

    Future<void> openSheet() async {
      await showAppAccountSheet(
        context,
        appLabel: label,
        packageName: packageName,
        onCreateAccount: () => unawaited(context.push(AppRoutes.cuentaNueva)),
      );
      onAssigned();
    }

    return InkWell(
      onTap: () => unawaited(openSheet()),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (waiting > 0) ...[
                  const SizedBox(width: 8),
                  Text(
                    '$waiting esperando',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: tokens.accentOnSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    accountText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                Icon(
                  Icons.expand_more,
                  size: 18,
                  color: tokens.colors.textSecondary,
                ),
              ],
            ),
            if (assigned.length > 1) ...[
              const SizedBox(height: 4),
              Text(
                'Se distinguen por los últimos 4 dígitos de cada cuenta.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tokens.colors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Abre la hoja para elegir a qué cuenta va una app.
Future<void> showAppAccountSheet(
  BuildContext context, {
  required String appLabel,
  required String packageName,
  required VoidCallback onCreateAccount,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _AppAccountSheet(
      appLabel: appLabel,
      packageName: packageName,
      onCreateAccount: onCreateAccount,
    ),
  );
}

/// La hoja con las cuentas no archivadas y la opción de crear una.
class _AppAccountSheet extends ConsumerWidget {
  const new({
    required this.appLabel,
    required this.packageName,
    required this.onCreateAccount,
  });

  final String appLabel;
  final String packageName;
  final VoidCallback onCreateAccount;

  /// Cierra la hoja y asigna (o quita) la cuenta; al volver, la sección corre
  /// de nuevo el procesador.
  Future<void> _assign(WidgetRef ref, BuildContext context, Account account) {
    final controller = ref.read(accountsProvider.notifier);
    Navigator.of(context).pop();
    return controller.setNotificationPackage(
      account.id,
      account.notificationPackage == packageName ? null : packageName,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final accounts = ref.watch(activeAccountsProvider);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              8,
            ),
            child: Text(
              '¿A qué cuenta va $appLabel?',
              style: theme.textTheme.titleMedium,
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final account in accounts)
                  _AccountOption(
                    account: account,
                    assigned: account.notificationPackage == packageName,
                    onTap: () => unawaited(_assign(ref, context, account)),
                  ),
              ],
            ),
          ),
          Divider(height: 1, color: tokens.colors.border),
          ListTile(
            leading: Icon(Icons.add, color: tokens.accentOnSurface),
            title: const Text('Crear cuenta'),
            onTap: () {
              Navigator.of(context).pop();
              onCreateAccount();
            },
          ),
        ],
      ),
    );
  }
}

/// Una cuenta dentro de la hoja, con su marca si ya alimenta la app.
class _AccountOption extends StatelessWidget {
  const new({
    required this.account,
    required this.assigned,
    required this.onTap,
  });

  final Account account;
  final bool assigned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final last4 = account.last4;
    return ListTile(
      title: Text(account.name),
      subtitle: last4 == null || last4.isEmpty ? null : Text('•••• $last4'),
      trailing: assigned
          ? Icon(Icons.check_circle, color: tokens.accentOnSurface)
          : null,
      onTap: onTap,
    );
  }
}
