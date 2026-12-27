import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/theme/app_shape.dart';
import 'package:mi_plata/app/theme/app_tokens.dart';
import 'package:mi_plata/core/utils/dates.dart';
import 'package:mi_plata/core/utils/money.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/widgets/choice.dart';

/// Lo que devuelve la hoja de cuenta y fecha: la cuenta y el día elegidos.
typedef AccountDate = ({String? accountId, DateTime date});

/// Abre la hoja "¿De dónde salió?" / "¿Cuándo?" y devuelve lo elegido.
Future<AccountDate?> showAccountDateSheet(
  BuildContext context, {
  required List<Account> accounts,
  required Map<String, int> balances,
  required String? accountId,
  required DateTime date,
}) {
  return showModalBottomSheet<AccountDate>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => AccountDateSheet(
      accounts: accounts,
      balances: balances,
      accountId: accountId,
      date: date,
    ),
  );
}

/// Hoja única con "¿De dónde salió?" y "¿Cuándo?".
class AccountDateSheet extends StatefulWidget {
  const new({
    required this.accounts,
    required this.balances,
    required this.accountId,
    required this.date,
    super.key,
  });

  final List<Account> accounts;
  final Map<String, int> balances;
  final String? accountId;
  final DateTime date;

  @override
  State<AccountDateSheet> createState() => _AccountDateSheetState();
}

class _AccountDateSheetState extends State<AccountDateSheet> {
  late String? _accountId;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    _accountId = widget.accountId;
    _date = widget.date;
  }

  bool get _isToday => _sameDay(_date, DateTime.now());

  bool get _isYesterday =>
      _sameDay(_date, DateTime.now().subtract(const Duration(days: 1)));

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _selectToday() => setState(() => _date = DateTime.now());

  void _selectYesterday() =>
      setState(() => _date = DateTime.now().subtract(const Duration(days: 1)));

  Future<void> _pickOther() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now) ? now : _date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null) {
      return;
    }
    setState(
      () => _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        now.hour,
        now.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('¿De dónde salió?', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final account in widget.accounts)
                      _AccountOption(
                        account: account,
                        balance:
                            widget.balances[account.id] ??
                            account.openingBalance,
                        selected: account.id == _accountId,
                        onTap: () => setState(() => _accountId = account.id),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('¿Cuándo?', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Choice(label: 'Hoy', selected: _isToday, onTap: _selectToday),
                const SizedBox(width: AppSpacing.sm),
                Choice(
                  label: 'Ayer',
                  selected: _isYesterday,
                  onTap: _selectYesterday,
                ),
                const SizedBox(width: AppSpacing.sm),
                Choice(
                  label: 'Otro día',
                  selected: !_isToday && !_isYesterday,
                  onTap: _pickOther,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(formatLongDateEs(_date), style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context)
                      .pop((accountId: _accountId, date: _date)),
              child: const Text('Listo'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una cuenta dentro de la hoja de cuenta y fecha.
class _AccountOption extends StatelessWidget {
  const new({
    required this.account,
    required this.balance,
    required this.selected,
    required this.onTap,
  });

  final Account account;
  final int balance;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppRadius.badge);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: selected ? tokens.accentTint : tokens.colors.card,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? tokens.accent : tokens.colors.border,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    account.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? tokens.accentOnSurface
                          : tokens.colors.textPrimary,
                    ),
                  ),
                ),
                Text(formatCop(balance), style: theme.textTheme.bodySmall),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 20,
                  color: selected ? tokens.accent : tokens.colors.controlBorder,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
