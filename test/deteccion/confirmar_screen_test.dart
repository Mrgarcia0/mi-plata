import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mi_plata/app/theme/app_accent.dart';
import 'package:mi_plata/app/theme/app_theme.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/categorias/application/categories_repository.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mi_plata/features/movimientos/presentation/confirmar/confirmar_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../support/deteccion_test_support.dart';

class _MockCategoriesRepository extends Mock implements CategoriesRepository;

Account _account({required String id, required String name}) =>
    Account(id: id, userId: 'u-1', name: name, kind: AccountKind.ahorros);

Category _category({
  String id = 'cat-1',
  String name = 'Comida',
  MovementDirection kind = MovementDirection.gasto,
}) => Category(id: id, userId: 'u-1', name: name, kind: kind);

Transaction _tx({
  String id = 'tx-1',
  int amount = 46900,
  MovementDirection direction = MovementDirection.gasto,
  TransactionStatus status = TransactionStatus.pendiente,
  String accountId = 'acc-1',
  String? merchant,
  String? categoryId,
  String? transferGroupId,
  String? cardLast4,
  DateTime? occurredAt,
}) => Transaction(
  id: id,
  userId: 'u-1',
  accountId: accountId,
  amount: amount,
  direction: direction,
  occurredAt: occurredAt ?? DateTime(2026, 12, 22, 15),
  status: status,
  merchant: merchant,
  categoryId: categoryId,
  transferGroupId: transferGroupId,
  cardLast4: cardLast4,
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

  Future<void> pumpConfirmar(
    WidgetTester tester, {
    required List<Transaction> transactions,
    List<Category> categories = const [],
    List<Account> accounts = const [],
    String? startId,
    Brightness brightness = Brightness.light,
  }) async {
    when(() => accountsRepository.fetchAccounts())
        .thenAnswer((_) async => accounts);
    when(() => accountsRepository.fetchBalances()).thenAnswer((_) async => []);
    when(() => categoriesRepository.fetchCategories())
        .thenAnswer((_) async => categories);
    when(() => transactionsRepository.fetchTransactions())
        .thenAnswer((_) async => transactions);
    when(() => transactionsRepository.fetchPendingTransactions()).thenAnswer(
      (_) async => transactions
          .where((t) => t.status == TransactionStatus.pendiente)
          .toList(),
    );
    when(
      () => transactionsRepository.confirmDetectedTransaction(
        id: any(named: 'id'),
        categoryId: any(named: 'categoryId'),
        accountId: any(named: 'accountId'),
      ),
    ).thenAnswer((_) async {});
    when(() => transactionsRepository.discardDetectedTransaction(any()))
        .thenAnswer((_) async {});
    when(
      () => transactionsRepository.confirmTransferGroup(
        groupId: any(named: 'groupId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async {});
    when(() => transactionsRepository.discardTransferGroup(any()))
        .thenAnswer((_) async {});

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
          home: ConfirmarScreen(startId: startId),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('el "1 de N" avanza al confirmar y termina en ¡Todo al día!', (
    tester,
  ) async {
    await pumpConfirmar(
      tester,
      transactions: [
        _tx(id: 'nuevo', occurredAt: DateTime(2026, 12, 22, 16)),
        _tx(id: 'viejo', occurredAt: DateTime(2026, 12, 22, 15)),
      ],
      categories: [_category()],
    );

    expect(find.text('1 de 2'), findsOneWidget);

    await tester.tap(find.text('Comida'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Confirmar'));
    await tester.pumpAndSettle();

    verify(
      () => transactionsRepository.confirmDetectedTransaction(
        id: 'nuevo',
        categoryId: 'cat-1',
        accountId: any(named: 'accountId'),
      ),
    ).called(1);
    expect(find.text('2 de 2'), findsOneWidget);

    await tester.tap(find.text('Comida'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Confirmar'));
    await tester.pumpAndSettle();

    expect(find.text('¡Todo al día!'), findsOneWidget);
  });

  testWidgets('descartar pasa al siguiente', (tester) async {
    await pumpConfirmar(
      tester,
      transactions: [
        _tx(id: 'nuevo', occurredAt: DateTime(2026, 12, 22, 16)),
        _tx(id: 'viejo', occurredAt: DateTime(2026, 12, 22, 15)),
      ],
    );

    expect(find.text('1 de 2'), findsOneWidget);

    await tester.tap(find.text('No es mío'));
    await tester.pumpAndSettle();

    verify(() => transactionsRepository.discardDetectedTransaction('nuevo'))
        .called(1);
    expect(find.text('2 de 2'), findsOneWidget);
  });

  testWidgets('Confirmar está deshabilitado hasta elegir la categoría', (
    tester,
  ) async {
    await pumpConfirmar(
      tester,
      transactions: [_tx()],
      categories: [_category()],
    );

    final disabled = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Confirmar'),
    );
    expect(disabled.onPressed, isNull);

    await tester.tap(find.text('Comida'));
    await tester.pump();

    final enabled = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Confirmar'),
    );
    expect(enabled.onPressed, isNotNull);
  });

  testWidgets('el monto detectado se muestra con su detalle', (tester) async {
    await pumpConfirmar(
      tester,
      transactions: [
        _tx(
          merchant: 'Éxito',
          cardLast4: '4417',
          occurredAt: DateTime(2026, 12, 22, 16, 5),
        ),
      ],
      accounts: [_account(id: 'acc-1', name: 'Ahorros')],
      categories: [_category()],
    );

    expect(find.text('Movimiento detectado'), findsOneWidget);
    expect(find.text('\u2212\$46.900'), findsOneWidget);
    expect(find.textContaining('Éxito'), findsOneWidget);
    expect(find.textContaining('*4417'), findsOneWidget);
  });

  testWidgets('la sugerencia por comercio marca la categoría y la explica', (
    tester,
  ) async {
    await pumpConfirmar(
      tester,
      transactions: [
        _tx(
          id: 'pendiente',
          merchant: 'Éxito',
          occurredAt: DateTime(2026, 12, 22, 16),
        ),
        _tx(
          id: 'previo',
          merchant: 'Éxito',
          status: TransactionStatus.confirmado,
          categoryId: 'cat-mercado',
          occurredAt: DateTime(2026, 12, 20, 10),
        ),
      ],
      categories: [
        _category(id: 'cat-mercado', name: 'Mercado'),
        _category(),
      ],
    );

    expect(
      find.textContaining(
        'Sugerido porque la última vez en Éxito elegiste Mercado',
      ),
      findsOneWidget,
    );
    // La sugerida queda marcada: el botón Confirmar ya está habilitado.
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Confirmar'),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('la transferencia se ve como una sola fila y se confirma', (
    tester,
  ) async {
    await pumpConfirmar(
      tester,
      transactions: [
        _tx(
          id: 'sale',
          transferGroupId: 'g1',
          accountId: 'acc-nubank',
          occurredAt: DateTime(2026, 12, 22, 16),
        ),
        _tx(
          id: 'entra',
          transferGroupId: 'g1',
          accountId: 'acc-nequi',
          direction: MovementDirection.ingreso,
          occurredAt: DateTime(2026, 12, 22, 16, 1),
        ),
      ],
      accounts: [
        _account(id: 'acc-nubank', name: 'Nubank'),
        _account(id: 'acc-nequi', name: 'Nequi'),
      ],
    );

    expect(find.text('1 de 1'), findsOneWidget);
    expect(find.text('Transferencia entre tus cuentas'), findsOneWidget);
    expect(find.text('Nubank → Nequi'), findsOneWidget);
    expect(find.text(r'$46.900'), findsOneWidget);
    expect(
      find.text(
        'No cambia lo que te queda: solo movió plata entre tus cuentas.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Confirmar transferencia'));
    await tester.pumpAndSettle();

    verify(
      () => transactionsRepository.confirmTransferGroup(
        groupId: 'g1',
        categoryId: any(named: 'categoryId'),
      ),
    ).called(1);
    expect(find.text('¡Todo al día!'), findsOneWidget);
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

          await pumpConfirmar(
            tester,
            transactions: [
              _tx(
                merchant: 'Supermercado Éxito Calle 80 Conquistadores',
                cardLast4: '4417',
                occurredAt: DateTime(2026, 12, 22, 16, 5),
              ),
            ],
            accounts: [_account(id: 'acc-1', name: 'Ahorros del banco')],
            categories: [
              _category(),
              _category(id: 'cat-2', name: 'Transporte'),
              _category(id: 'cat-3', name: 'Mercado'),
              _category(id: 'cat-4', name: 'Servicios'),
            ],
            brightness: brightness,
          );

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
