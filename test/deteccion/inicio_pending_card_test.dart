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
import 'package:mi_plata/features/inicio/presentation/inicio_screen.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mocktail/mocktail.dart';

import '../support/deteccion_test_support.dart';

class _MockCategoriesRepository extends Mock implements CategoriesRepository;

Account _account({String id = 'acc-1', String name = 'Ahorros'}) =>
    Account(id: id, userId: 'u-1', name: name, kind: AccountKind.ahorros);

Transaction _tx({
  String id = 'tx-1',
  int amount = 46900,
  TransactionStatus status = TransactionStatus.pendiente,
  MovementDirection direction = MovementDirection.gasto,
  String? merchant,
  DateTime? occurredAt,
}) => Transaction(
  id: id,
  userId: 'u-1',
  accountId: 'acc-1',
  amount: amount,
  direction: direction,
  occurredAt: occurredAt ?? DateTime.now(),
  status: status,
  merchant: merchant,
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

  Future<void> pumpInicio(
    WidgetTester tester, {
    required List<Transaction> transactions,
    Brightness brightness = Brightness.light,
  }) async {
    when(() => accountsRepository.fetchAccounts())
        .thenAnswer((_) async => [_account()]);
    when(() => accountsRepository.fetchBalances()).thenAnswer((_) async => []);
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
          home: const InicioScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('la tarjeta aparece cuando hay movimientos por confirmar', (
    tester,
  ) async {
    await pumpInicio(tester, transactions: [_tx()]);

    expect(find.text('1 movimiento por confirmar'), findsOneWidget);
    expect(find.text('Detectados de tus notificaciones'), findsOneWidget);
  });

  testWidgets('la tarjeta no aparece cuando no hay pendientes', (tester) async {
    await pumpInicio(
      tester,
      transactions: [_tx(status: TransactionStatus.confirmado)],
    );

    expect(find.text('1 movimiento por confirmar'), findsNothing);
    expect(find.text('Detectados de tus notificaciones'), findsNothing);
  });

  testWidgets('la tarjeta usa el plural con varios pendientes', (tester) async {
    await pumpInicio(
      tester,
      transactions: [
        _tx(id: 'a'),
        _tx(id: 'b'),
      ],
    );

    expect(find.text('2 movimientos por confirmar'), findsOneWidget);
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

          await pumpInicio(
            tester,
            transactions: [
              _tx(id: 'a', merchant: 'Panadería La Espiga del Barrio'),
              _tx(id: 'b', status: TransactionStatus.confirmado),
            ],
            brightness: brightness,
          );

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
