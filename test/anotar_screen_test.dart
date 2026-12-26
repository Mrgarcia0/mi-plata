import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mi_plata/app/theme/app_accent.dart';
import 'package:mi_plata/app/theme/app_colors.dart';
import 'package:mi_plata/app/theme/app_theme.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/atajos/application/shortcuts_providers.dart';
import 'package:mi_plata/features/atajos/application/shortcuts_repository.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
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

class _MockShortcutsRepository extends Mock implements ShortcutsRepository;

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

Shortcut _shortcut({
  String id = 'sh-1',
  String name = 'Almuerzo',
  MovementDirection direction = MovementDirection.gasto,
  int? amount = 18000,
  String? categoryId = 'cat-1',
  String? accountId = 'acc-1',
  String? icon,
  int position = 0,
  int useCount = 0,
}) => Shortcut(
  id: id,
  userId: 'u-1',
  name: name,
  direction: direction,
  amount: amount,
  categoryId: categoryId,
  accountId: accountId,
  icon: icon,
  position: position,
  useCount: useCount,
);

Transaction _transaction({
  String id = 'tx-1',
  int amount = 18000,
  MovementDirection direction = MovementDirection.gasto,
}) => Transaction(
  id: id,
  userId: 'u-1',
  accountId: 'acc-1',
  amount: amount,
  direction: direction,
  occurredAt: DateTime.now(),
);

void main() {
  late _MockAccountsRepository accountsRepository;
  late _MockCategoriesRepository categoriesRepository;
  late _MockTransactionsRepository transactionsRepository;
  late _MockShortcutsRepository shortcutsRepository;

  setUpAll(() {
    // mocktail necesita valores por defecto para `any()` en tipos propios.
    registerFallbackValue(MovementDirection.gasto);
    registerFallbackValue(DateTime(2024));
  });

  setUp(() {
    accountsRepository = _MockAccountsRepository();
    categoriesRepository = _MockCategoriesRepository();
    transactionsRepository = _MockTransactionsRepository();
    shortcutsRepository = _MockShortcutsRepository();
  });

  Future<void> pumpAnotar(
    WidgetTester tester, {
    List<Account> accounts = const [],
    List<Category> categories = const [],
    List<Shortcut> shortcuts = const [],
    Brightness brightness = Brightness.light,
  }) async {
    when(() => accountsRepository.fetchAccounts())
        .thenAnswer((_) async => accounts);
    when(() => categoriesRepository.fetchCategories())
        .thenAnswer((_) async => categories);
    when(() => transactionsRepository.fetchTransactions())
        .thenAnswer((_) async => const <Transaction>[]);
    when(() => shortcutsRepository.fetchShortcuts(any()))
        .thenAnswer((invocation) async {
          final direction =
              invocation.positionalArguments.first as MovementDirection;
          return shortcuts
              .where((shortcut) => shortcut.direction == direction)
              .toList();
        });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountsRepositoryProvider.overrideWithValue(accountsRepository),
          categoriesRepositoryProvider.overrideWithValue(categoriesRepository),
          transactionsRepositoryProvider.overrideWithValue(
            transactionsRepository,
          ),
          shortcutsRepositoryProvider.overrideWithValue(shortcutsRepository),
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

  /// Deja correr los temporizadores pendientes (✓ del atajo y SnackBar).
  Future<void> flushTimers(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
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

  group('iconForCategoryName', () {
    test('asigna el ícono que corresponde al nombre', () {
      expect(iconForCategoryName('Comida'), Icons.restaurant);
      expect(iconForCategoryName('Mercado'), Icons.shopping_cart);
      expect(iconForCategoryName('Transporte'), Icons.directions_bus);
      expect(iconForCategoryName('Hogar'), Icons.home);
      expect(iconForCategoryName('Servicios'), Icons.receipt_long);
      expect(iconForCategoryName('Salidas'), Icons.celebration);
      expect(iconForCategoryName('Salud'), Icons.favorite);
      expect(iconForCategoryName('Sueldo'), Icons.payments);
      expect(iconForCategoryName('Transferencia'), Icons.swap_horiz);
      expect(iconForCategoryName('Ventas'), Icons.storefront);
      expect(iconForCategoryName('Otros'), Icons.more_horiz);
    });

    test('ignora mayúsculas y espacios del nombre', () {
      expect(iconForCategoryName('  comida  '), Icons.restaurant);
    });

    test('usa un ícono genérico para nombres desconocidos', () {
      expect(iconForCategoryName('Cualquiera'), Icons.label_outline);
      expect(iconForCategoryName(''), Icons.label_outline);
    });
  });

  testWidgets('el estado vacío invita a crear el primer atajo', (tester) async {
    await pumpAnotar(tester, accounts: [_account()]);

    expect(
      find.text('Guarda aquí lo que pagas seguido y anótalo con un toque'),
      findsOneWidget,
    );
    expect(find.text('Crear mi primer atajo'), findsOneWidget);
  });

  testWidgets(
    'el botón Guardar está deshabilitado sin categoría y explica qué falta',
    (tester) async {
      await pumpAnotar(
        tester,
        accounts: [_account()],
        categories: [_category(name: 'Comida')],
      );

      await tester.tap(find.text('5'));
      await tester.pump();
      await tester.tap(find.text('000'));
      await tester.pumpAndSettle();

      final disabled = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Guardar'),
      );
      expect(disabled.onPressed, isNull);
      expect(find.text('Falta la categoría.'), findsOneWidget);

      // La categoría se elige desde la hoja "¿En qué fue?".
      await tester.tap(find.text('Categoría'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Comida'));
      await tester.pumpAndSettle();

      final enabled = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Guardar'),
      );
      expect(enabled.onPressed, isNotNull);
      expect(find.text('Falta la categoría.'), findsNothing);
    },
  );

  testWidgets('el gasto se muestra con signo negativo en el color principal', (
    tester,
  ) async {
    await pumpAnotar(
      tester,
      accounts: [_account()],
      categories: [_category(name: 'Comida')],
    );

    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.tap(find.text('8'));
    await tester.pump();
    await tester.tap(find.text('000'));
    await tester.pumpAndSettle();

    final amount = tester.widget<Text>(find.text('\u2212\$18.000'));
    expect(amount.style?.color, AppColors.light.textPrimary);
  });

  testWidgets('el ingreso se muestra con signo positivo en el color positivo', (
    tester,
  ) async {
    await pumpAnotar(
      tester,
      accounts: [_account()],
      categories: [
        _category(name: 'Sueldo', kind: MovementDirection.ingreso),
      ],
    );

    await tester.tap(find.text('Ingreso'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.tap(find.text('8'));
    await tester.pump();
    await tester.tap(find.text('000'));
    await tester.pumpAndSettle();

    final amount = tester.widget<Text>(find.text(r'+$18.000'));
    expect(amount.style?.color, AppColors.light.positive);
  });

  testWidgets('un atajo fijo crea el movimiento y ofrece deshacer', (
    tester,
  ) async {
    when(
      () => transactionsRepository.createTransaction(
        accountId: any(named: 'accountId'),
        amount: any(named: 'amount'),
        direction: any(named: 'direction'),
        occurredAt: any(named: 'occurredAt'),
        categoryId: any(named: 'categoryId'),
        merchant: any(named: 'merchant'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => _transaction());
    when(() => shortcutsRepository.registerUse(any())).thenAnswer((_) async {});
    when(() => transactionsRepository.deleteTransaction(any()))
        .thenAnswer((_) async {});

    await pumpAnotar(
      tester,
      accounts: [_account()],
      categories: [_category(name: 'Comida')],
      shortcuts: [_shortcut()],
    );

    await tester.tap(find.text('Almuerzo'));
    await tester.pumpAndSettle();

    verify(
      () => transactionsRepository.createTransaction(
        accountId: 'acc-1',
        amount: 18000,
        direction: MovementDirection.gasto,
        occurredAt: any(named: 'occurredAt'),
        categoryId: 'cat-1',
      ),
    ).called(1);
    verify(() => shortcutsRepository.registerUse('sh-1')).called(1);
    expect(find.text('Almuerzo · \u2212\$18.000 anotado'), findsOneWidget);
    expect(find.text('Deshacer'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    verify(() => transactionsRepository.deleteTransaction('tx-1')).called(1);

    await flushTimers(tester);
  });

  testWidgets(
    'un atajo de monto variable carga la categoría y la cuenta sin guardar',
    (tester) async {
      await pumpAnotar(
        tester,
        accounts: [_account(name: 'Ahorros del banco')],
        categories: [_category(name: 'Comida')],
        shortcuts: [_shortcut(id: 'sh-2', name: 'Mercado', amount: null)],
      );

      await tester.tap(find.text('Mercado'));
      await tester.pumpAndSettle();

      verifyNever(
        () => transactionsRepository.createTransaction(
          accountId: any(named: 'accountId'),
          amount: any(named: 'amount'),
          direction: any(named: 'direction'),
          occurredAt: any(named: 'occurredAt'),
          categoryId: any(named: 'categoryId'),
          merchant: any(named: 'merchant'),
          note: any(named: 'note'),
        ),
      );
      verifyNever(() => shortcutsRepository.registerUse(any()));

      // La categoría quedó puesta en el botón y la cuenta en la línea de abajo.
      expect(find.text('Comida'), findsOneWidget);
      expect(find.text(r'$0'), findsOneWidget);
      expect(
        find.text('Mercado no tiene monto fijo: escribe cuánto fue'),
        findsOneWidget,
      );
      expect(find.textContaining('Ahorros del banco'), findsOneWidget);
    },
  );

  testWidgets(
    'guardar con "Guardar también como atajo" crea el movimiento y el atajo',
    (tester) async {
      when(
        () => transactionsRepository.createTransaction(
          accountId: any(named: 'accountId'),
          amount: any(named: 'amount'),
          direction: any(named: 'direction'),
          occurredAt: any(named: 'occurredAt'),
          categoryId: any(named: 'categoryId'),
          merchant: any(named: 'merchant'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => _transaction());
      when(
        () => shortcutsRepository.createShortcut(
          name: any(named: 'name'),
          direction: any(named: 'direction'),
          amount: any(named: 'amount'),
          categoryId: any(named: 'categoryId'),
          accountId: any(named: 'accountId'),
          icon: any(named: 'icon'),
          position: any(named: 'position'),
        ),
      ).thenAnswer((_) async => _shortcut());

      await pumpAnotar(
        tester,
        accounts: [_account()],
        categories: [_category(name: 'Comida')],
      );

      await tester.tap(find.text('1'));
      await tester.pump();
      await tester.tap(find.text('8'));
      await tester.pump();
      await tester.tap(find.text('000'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Categoría'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Comida'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guardar también como atajo'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
      await tester.pumpAndSettle();

      verify(
        () => transactionsRepository.createTransaction(
          accountId: 'acc-1',
          amount: 18000,
          direction: MovementDirection.gasto,
          occurredAt: any(named: 'occurredAt'),
          categoryId: 'cat-1',
        ),
      ).called(1);
      verify(
        () => shortcutsRepository.createShortcut(
          name: 'Comida',
          direction: MovementDirection.gasto,
          amount: 18000,
          categoryId: 'cat-1',
          accountId: 'acc-1',
          icon: any(named: 'icon'),
          position: any(named: 'position'),
        ),
      ).called(1);

      await flushTimers(tester);
    },
  );

  testWidgets('guardar un atajo de monto variable registra su uso', (
    tester,
  ) async {
    when(
      () => transactionsRepository.createTransaction(
        accountId: any(named: 'accountId'),
        amount: any(named: 'amount'),
        direction: any(named: 'direction'),
        occurredAt: any(named: 'occurredAt'),
        categoryId: any(named: 'categoryId'),
        merchant: any(named: 'merchant'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => _transaction(amount: 5000));
    when(() => shortcutsRepository.registerUse(any())).thenAnswer((_) async {});

    await pumpAnotar(
      tester,
      accounts: [_account()],
      categories: [_category(name: 'Comida')],
      shortcuts: [_shortcut(id: 'sh-2', name: 'Mercado', amount: null)],
    );

    await tester.tap(find.text('Mercado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.tap(find.text('000'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();

    verify(
      () => transactionsRepository.createTransaction(
        accountId: 'acc-1',
        amount: 5000,
        direction: MovementDirection.gasto,
        occurredAt: any(named: 'occurredAt'),
        categoryId: 'cat-1',
      ),
    ).called(1);
    verify(() => shortcutsRepository.registerUse('sh-2')).called(1);
    verifyNever(
      () => shortcutsRepository.createShortcut(
        name: any(named: 'name'),
        direction: any(named: 'direction'),
        amount: any(named: 'amount'),
        categoryId: any(named: 'categoryId'),
        accountId: any(named: 'accountId'),
        icon: any(named: 'icon'),
        position: any(named: 'position'),
      ),
    );

    await flushTimers(tester);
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

          await pumpAnotar(
            tester,
            accounts: [_account(name: 'Ahorros del banco')],
            categories: [
              _category(name: 'Comida'),
              _category(id: 'cat-2', name: 'Transporte'),
            ],
            shortcuts: [
              _shortcut(id: 's1'),
              _shortcut(
                id: 's2',
                name: 'Bus',
                amount: 2500,
                categoryId: 'cat-2',
                position: 1,
              ),
              _shortcut(id: 's3', name: 'Mercado', amount: null, position: 2),
              _shortcut(id: 's4', name: 'Café', amount: 4000, position: 3),
              _shortcut(id: 's5', name: 'Taxi', amount: 9000, position: 4),
              _shortcut(id: 's6', name: 'Panadería', amount: 3000, position: 5),
              _shortcut(id: 's7', name: 'Lonche', amount: 6000, position: 6),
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
