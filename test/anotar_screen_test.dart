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
import 'package:mi_plata/features/cuentas/application/accounts_repository.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/application/transactions_repository.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockAccountsRepository extends Mock implements AccountsRepository;

class _MockCategoriesRepository extends Mock implements CategoriesRepository;

class _MockTransactionsRepository extends Mock
    implements TransactionsRepository;

Account _account({
  String id = 'acc-1',
  String name = 'Cuenta',
  bool archived = false,
}) => Account(
  id: id,
  userId: 'u-1',
  name: name,
  kind: AccountKind.efectivo,
  archived: archived,
);

Category _category({
  String id = 'cat-1',
  String name = 'Categoría',
  MovementDirection kind = MovementDirection.gasto,
  bool archived = false,
}) =>
    Category(id: id, userId: 'u-1', name: name, kind: kind, archived: archived);

void main() {
  late _MockAccountsRepository accountsRepository;
  late _MockCategoriesRepository categoriesRepository;
  late _MockTransactionsRepository transactionsRepository;

  setUp(() {
    accountsRepository = _MockAccountsRepository();
    categoriesRepository = _MockCategoriesRepository();
    transactionsRepository = _MockTransactionsRepository();
  });

  Future<void> pumpAnotar(
    WidgetTester tester, {
    List<Account> accounts = const [],
    List<Category> categories = const [],
    Brightness brightness = Brightness.light,
  }) async {
    when(() => accountsRepository.fetchAccounts())
        .thenAnswer((_) async => accounts);
    when(() => categoriesRepository.fetchCategories())
        .thenAnswer((_) async => categories);
    when(() => transactionsRepository.fetchTransactions())
        .thenAnswer((_) async => const <Transaction>[]);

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
          home: const AnotarScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('orderCategoriesForPicker', () {
    test('ordena alfabéticamente y deja "Otros" al final', () {
      final categories = [
        _category(id: 'c1', name: 'Otros'),
        _category(id: 'c2', name: 'Transporte'),
        _category(id: 'c3', name: 'Comida'),
        _category(id: 'c4', name: 'Arriendo'),
      ];

      final ordered = orderCategoriesForPicker(categories);

      expect(ordered.map((category) => category.name).toList(), [
        'Arriendo',
        'Comida',
        'Transporte',
        'Otros',
      ]);
    });

    test('no modifica la lista original', () {
      final categories = [
        _category(id: 'c1', name: 'Otros'),
        _category(id: 'c2', name: 'Comida'),
      ];

      orderCategoriesForPicker(categories);

      expect(categories.map((category) => category.name).toList(), [
        'Otros',
        'Comida',
      ]);
    });
  });

  testWidgets(
    'el botón Guardar está deshabilitado sin categoría y explica qué falta',
    (tester) async {
      await pumpAnotar(
        tester,
        accounts: [_account()],
        categories: [_category(id: 'c1', name: 'Comida')],
      );

      await tester.tap(find.text('5'));
      await tester.pump();
      await tester.tap(find.text('000'));
      await tester.pumpAndSettle();

      final disabled = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(disabled.onPressed, isNull);
      expect(find.text('Falta la categoría.'), findsOneWidget);

      await tester.tap(find.text('Comida'));
      await tester.pumpAndSettle();

      final enabled = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(enabled.onPressed, isNotNull);
      expect(find.text('Falta la categoría.'), findsNothing);
    },
  );

  for (final size in const [Size(360, 640), Size(412, 915)]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'no desborda en ${size.width}x${size.height} (${brightness.name})',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await pumpAnotar(
            tester,
            accounts: [_account(name: 'Ahorros del banco')],
            categories: [
              _category(id: 'c1', name: 'Comida'),
              _category(id: 'c2', name: 'Transporte'),
            ],
            brightness: brightness,
          );

          await tester.tap(find.text('9'));
          await tester.pump();
          await tester.tap(find.text('000'));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
