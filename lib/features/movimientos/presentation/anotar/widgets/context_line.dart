import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';

/// Línea "desde Cuenta · Fecha" que abre la hoja de cuenta y fecha.
class ContextLine extends StatelessWidget {
  const new({
    required this.accountName,
    required this.dateLabel,
    required this.onTap,
    super.key,
  });

  final String accountName;
  final String dateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final base = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 14,
      color: tokens.colors.textSecondary,
    );
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 18,
                color: tokens.colors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'desde ', style: base),
                      TextSpan(
                        text: accountName,
                        style: base?.copyWith(
                          color: tokens.accentOnSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: ' · $dateLabel', style: base),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.expand_more,
                size: 18,
                color: tokens.colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
