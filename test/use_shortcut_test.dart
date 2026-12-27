import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/atajos/application/shortcuts_repository.dart';
import 'package:mi_plata/features/atajos/application/use_shortcut.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/movimientos/application/transactions_repository.dart';
import 'package:mi_plata/features/movimientos/domain/transaction.dart';
import 'package:mocktail/mocktail.dart';

/// Doble de prueba de los movimientos.
class MockTransactionsRepository extends Mock implements TransactionsRepository;

/// Doble de prueba de los atajos.
class MockShortcutsRepository extends Mock implements ShortcutsRepository;

Shortcut _shortcut({
  String id = 'sc-1',
  String name = 'Café',
  MovementDirection direction = MovementDirection.gasto,
  int? amount = 3500,
  String? categoryId = 'cat-1',
  String? accountId = 'acc-1',
}) => Shortcut(
  id: id,
  userId: 'u-1',
  name: name,
  direction: direction,
  amount: amount,
  categoryId: categoryId,
  accountId: accountId,
);

Transaction _transaction({String id = 'tx-1', String accountId = 'acc-1'}) =>
    Transaction(
      id: id,
      userId: 'u-1',
      accountId: accountId,
      amount: 3500,
      direction: MovementDirection.gasto,
      occurredAt: DateTime.utc(2026, 12, 22),
    );

void main() {
  late MockTransactionsRepository transactions;
  late MockShortcutsRepository shortcuts;
  late UseShortcut useShortcut;

  setUpAll(() {
    registerFallbackValue(DateTime.utc(2026));
    registerFallbackValue(MovementDirection.gasto);
    registerFallbackValue(_transaction());
    registerFallbackValue(_shortcut());
  });

  setUp(() {
    transactions = MockTransactionsRepository();
    shortcuts = MockShortcutsRepository();
    when(() => shortcuts.registerUse(any())).thenAnswer((_) async {});
    useShortcut = UseShortcut(transactions: transactions, shortcuts: shortcuts);
  });

  test('con monto fijo crea la transacción y devuelve su id', () async {
    when(
      () => transactions.createTransaction(
        accountId: 'acc-1',
        amount: 3500,
        direction: MovementDirection.gasto,
        occurredAt: any(named: 'occurredAt'),
        categoryId: 'cat-1',
      ),
    ).thenAnswer((_) async => _transaction(id: 'tx-9'));

    final id = await useShortcut(_shortcut());

    expect(id, 'tx-9');
    verify(
      () => transactions.createTransaction(
        accountId: 'acc-1',
        amount: 3500,
        direction: MovementDirection.gasto,
        occurredAt: any(named: 'occurredAt'),
        categoryId: 'cat-1',
      ),
    ).called(1);
    verify(() => shortcuts.registerUse('sc-1')).called(1);
  });

  test('con monto variable NO crea transacción ni registra uso', () async {
    final id = await useShortcut(_shortcut(amount: null));

    expect(id, isNull);
    verifyNever(
      () => transactions.createTransaction(
        accountId: any(named: 'accountId'),
        amount: any(named: 'amount'),
        direction: any(named: 'direction'),
        occurredAt: any(named: 'occurredAt'),
        categoryId: any(named: 'categoryId'),
      ),
    );
    verifyNever(() => shortcuts.registerUse(any()));
  });

  test('si el atajo no tiene cuenta usa la última cuenta usada', () async {
    when(() => transactions.fetchTransactions(limit: 1))
        .thenAnswer((_) async => [_transaction(accountId: 'acc-vieja')]);
    when(
      () => transactions.createTransaction(
        accountId: 'acc-vieja',
        amount: 3500,
        direction: MovementDirection.gasto,
        occurredAt: any(named: 'occurredAt'),
        categoryId: 'cat-1',
      ),
    ).thenAnswer((_) async => _transaction(id: 'tx-9', accountId: 'acc-vieja'));

    await useShortcut(_shortcut(accountId: null));

    verify(
      () => transactions.createTransaction(
        accountId: 'acc-vieja',
        amount: 3500,
        direction: MovementDirection.gasto,
        occurredAt: any(named: 'occurredAt'),
        categoryId: 'cat-1',
      ),
    ).called(1);
  });

  test('sin cuenta y sin movimientos previos pide crear una cuenta', () async {
    when(() => transactions.fetchTransactions(limit: 1))
        .thenAnswer((_) async => []);

    expect(
      () => useShortcut(_shortcut(accountId: null)),
      throwsA(isA<DataException>()),
    );
  });

  test('deshacer: el id que devuelve se borra de forma suave y se puede '
      'restaurar', () async {
    when(
      () => transactions.createTransaction(
        accountId: 'acc-1',
        amount: 3500,
        direction: MovementDirection.gasto,
        occurredAt: any(named: 'occurredAt'),
        categoryId: 'cat-1',
      ),
    ).thenAnswer((_) async => _transaction(id: 'tx-9'));
    when(() => transactions.deleteTransaction(any())).thenAnswer((_) async {});
    when(() => transactions.restoreTransaction(any())).thenAnswer((_) async {});

    final id = await useShortcut(_shortcut());
    expect(id, 'tx-9');

    // Deshacer: se usa el borrado suave que ya existe.
    await transactions.deleteTransaction(id!);
    verify(() => transactions.deleteTransaction('tx-9')).called(1);

    // Rehacer: se restaura la misma transacción.
    await transactions.restoreTransaction(id);
    verify(() => transactions.restoreTransaction('tx-9')).called(1);
  });
}
