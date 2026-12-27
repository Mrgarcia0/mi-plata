import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mi_plata/app/theme/app_accent.dart';
import 'package:mi_plata/app/theme/app_theme.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/categorias/application/categories_repository.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mi_plata/features/movimientos/presentation/movimientos_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../support/deteccion_test_support.dart';

class _MockCategoriesRepository extends Mock implements CategoriesRepository;

Account _account({required String id, required String name}) =>
    Account(id: id, userId: 'u-1', name: name, kind: AccountKind.ahorros);

Transaction _tx({
  required String id,
  int amount = 46900,
  MovementDirection direction = MovementDirection.gasto,
  TransactionStatus status = TransactionStatus.confirmado,
  String accountId = 'acc-1',
  String? merchant,
  String? transferGroupId,
  DateTime? occurredAt,
}) => Transaction(
  id: id,
  userId: 'u-1',
  accountId: accountId,
  amount: amount,
  direction: direction,
  occurredAt: occurredAt ?? DateTime.now(),
  status: status,
  merchant: merchant,
  transferGroupId: transferGroupId,
);

void main() {
  late MockAccountsRepository accountsRepository;
  late _MockCategoriesRepository categoriesRepository;
  late MockTransactionsRepository transactionsRepository;

  setUp(() {
    accountsRepository = MockAccountsRepository();
    categoriesRepository = _MockCategoriesRepository();
    transactionsRepository = MockTransactionsRepository();
  });

  Future<void> pumpMovimientos(
    WidgetTester tester, {
    required List<Transaction> transactions,
    List<Account> accounts = const [],
    Brightness brightness = Brightness.light,
  }) async {
    when(() => accountsRepository.fetchAccounts())
        .thenAnswer((_) async => accounts);
    when(() => categoriesRepository.fetchCategories())
        .thenAnswer((_) async => []);
    when(() => transactionsRepository.fetchTransactions())
        .thenAnswer((_) async => transactions);
    when(() => transactionsRepository.fetchPendingTransactions()).thenAnswer(
      (_) async => transactions
          .where((t) => t.status == TransactionStatus.pendiente)
          .toList(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountsRepositoryProvider.overrideWithValue(accountsRepository),
          categoriesRepositoryProvider.overrideWithValue(categoriesRepository),
          transactionsRepositoryProvider.overrideWithValue(
            transactionsRepository,
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            accent: defaultAccentColor,
            brightness: brightness,
          ),
          home: const MovimientosScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('la sección Por confirmar lista los pendientes con su etiqueta', (
    tester,
  ) async {
    await pumpMovimientos(
      tester,
      transactions: [
        _tx(id: 'suelto', status: TransactionStatus.pendiente, merchant: 'Pan'),
        _tx(
          id: 'sale',
          status: TransactionStatus.pendiente,
          transferGroupId: 'g1',
          amount: 20000,
        ),
        _tx(
          id: 'entra',
          status: TransactionStatus.pendiente,
          transferGroupId: 'g1',
          accountId: 'acc-2',
          direction: MovementDirection.ingreso,
          amount: 20000,
        ),
      ],
      accounts: [
        _account(id: 'acc-1', name: 'Nubank'),
        _account(id: 'acc-2', name: 'Nequi'),
      ],
    );

    expect(find.text('Por confirmar (2)'), findsOneWidget);
    expect(find.text('Por confirmar'), findsNWidgets(2));
    expect(find.text('Transferencia'), findsOneWidget);
  });

  testWidgets('una transferencia confirmada se ve como una sola fila', (
    tester,
  ) async {
    await pumpMovimientos(
      tester,
      transactions: [
        _tx(id: 'sale', transferGroupId: 'g2', accountId: 'acc-nubank'),
        _tx(
          id: 'entra',
          transferGroupId: 'g2',
          accountId: 'acc-nequi',
          direction: MovementDirection.ingreso,
        ),
      ],
      accounts: [
        _account(id: 'acc-nubank', name: 'Nubank'),
        _account(id: 'acc-nequi', name: 'Nequi'),
      ],
    );

    expect(find.text('Transferencia'), findsOneWidget);
    expect(find.text('Nubank → Nequi'), findsOneWidget);
    // El monto va sin signo: no es ni gasto ni ingreso.
    expect(find.text(r'$46.900'), findsOneWidget);
  });

  testWidgets('los descartados no aparecen', (tester) async {
    await pumpMovimientos(
      tester,
      transactions: [
        _tx(id: 'visible', merchant: 'Tienda'),
        _tx(
          id: 'oculto',
          status: TransactionStatus.descartado,
          merchant: 'Fantasma',
        ),
      ],
      accounts: [_account(id: 'acc-1', name: 'Ahorros')],
    );

    expect(find.text('Tienda'), findsOneWidget);
    expect(find.text('Fantasma'), findsNothing);
  });

  for (final size in const [Size(360, 640), Size(412, 915)]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'no desborda en ${size.width}x${size.height} (${brightness.name})',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await pumpMovimientos(
            tester,
            transactions: [
              _tx(
                id: 'suelto',
                status: TransactionStatus.pendiente,
                merchant: 'Panadería La Espiga del Barrio',
              ),
              _tx(
                id: 'sale',
                status: TransactionStatus.pendiente,
                transferGroupId: 'g1',
                amount: 20000,
              ),
              _tx(
                id: 'entra',
                status: TransactionStatus.pendiente,
                transferGroupId: 'g1',
                accountId: 'acc-2',
                direction: MovementDirection.ingreso,
                amount: 20000,
              ),
            ],
            accounts: [
              _account(id: 'acc-1', name: 'Nubank Colombia'),
              _account(id: 'acc-2', name: 'Nequi Colombia'),
            ],
            brightness: brightness,
          );

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
