import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/deteccion/application/detection_processor.dart';
import 'package:mi_plata/features/deteccion/application/pending_movements_store.dart';
import 'package:mi_plata/features/deteccion/application/processed_notifications_store.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/deteccion_test_support.dart';

// Los cuatro ejemplos reales de transferencias entre cuentas propias.
CapturedNotification nequiRecibida() => CapturedNotification(
  id: 'nequi-recibida',
  packageName: 'com.nequi',
  appLabel: 'Nequi',
  title: 'Te enviaron plata por Bre-B',
  text: r'Te enviaron $2.000. Entra a tu app y revisa tu saldo.',
  capturedAt: DateTime(2025, 5, 17, 8, 5),
);

CapturedNotification nequiEnviada() => CapturedNotification(
  id: 'nequi-enviada',
  packageName: 'com.nequi',
  appLabel: 'Nequi',
  title: 'Envío de plata exitoso',
  text:
      r'Te contamos que el envío de plata por $2.000 fue exitoso. '
      'Puedes revisar en tus movimientos el detalle del envío.',
  capturedAt: DateTime(2025, 5, 17, 8, 6),
);

CapturedNotification nubankRecibida() => CapturedNotification(
  id: 'nubank-recibida',
  packageName: 'com.nubank',
  appLabel: 'Nubank',
  title: 'Recibiste 2.000,00 en tu cuenta',
  text: 'Te llegó dinero de JUAN PEREZ GOMEZ con tu llave.',
  capturedAt: DateTime(2025, 5, 17, 8, 7),
);

CapturedNotification nubankEnviada() => CapturedNotification(
  id: 'nubank-enviada',
  packageName: 'com.nubank',
  appLabel: 'Nubank',
  title: r'Enviaste $2.000,00',
  text: 'Le enviaste a JUA*** PER*** GOM*** en su cuenta de Nequi S.A. CF.',
  capturedAt: DateTime(2025, 5, 17, 8, 8),
);

Account account({
  required String id,
  required String packageName,
  String? last4,
}) => Account(
  id: id,
  userId: 'u-1',
  name: id,
  kind: AccountKind.ahorros,
  notificationPackage: packageName,
  last4: last4,
);

void main() {
  late FakeNotificationCaptureService capture;
  late MockAccountsRepository accountsRepository;
  late MockTransactionsRepository transactionsRepository;
  late MockProfilesRepository profilesRepository;
  late ProcessedNotificationsStore processedStore;
  late PendingMovementsStore pendingStore;

  setUpAll(() {
    registerFallbackValue(DateTime(2025, 5, 17));
    registerFallbackValue(MovementDirection.gasto);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    processedStore = ProcessedNotificationsStore(preferences);
    pendingStore = PendingMovementsStore(preferences);
    capture = FakeNotificationCaptureService();
    accountsRepository = MockAccountsRepository();
    transactionsRepository = MockTransactionsRepository();
    profilesRepository = MockProfilesRepository();

    when(
      () => transactionsRepository.upsertDetectedTransaction(
        accountId: any(named: 'accountId'),
        amount: any(named: 'amount'),
        direction: any(named: 'direction'),
        occurredAt: any(named: 'occurredAt'),
        externalRef: any(named: 'externalRef'),
        merchant: any(named: 'merchant'),
        cardLast4: any(named: 'cardLast4'),
        transferGroupId: any(named: 'transferGroupId'),
      ),
    ).thenAnswer((_) async {});
    when(() => profilesRepository.fetchDisplayName())
        .thenAnswer((_) async => 'Juan Perez Gomez');
  });

  DetectionProcessor buildProcessor() => DetectionProcessor(
    captureService: capture,
    processedStore: processedStore,
    pendingStore: pendingStore,
    accountsRepository: accountsRepository,
    transactionsRepository: transactionsRepository,
    profilesRepository: profilesRepository,
    newGroupId: () => 'grp-test',
  );

  test('una notificación de una app con cuenta crea un movimiento', () async {
    capture.captured = [nequiRecibida()];
    when(() => accountsRepository.fetchAccounts()).thenAnswer(
      (_) async => [account(id: 'acc-nequi', packageName: 'com.nequi')],
    );

    final summary = await buildProcessor().run();

    expect(summary.created, 1);
    expect(summary.transfers, 0);
    expect(summary.pendingAccount, 0);
    expect(summary.ignored, 0);
    verify(
      () => transactionsRepository.upsertDetectedTransaction(
        accountId: 'acc-nequi',
        amount: 2000,
        direction: MovementDirection.ingreso,
        occurredAt: any(named: 'occurredAt'),
        externalRef: 'nequi-recibida',
        merchant: any(named: 'merchant'),
        cardLast4: any(named: 'cardLast4'),
        transferGroupId: any(named: 'transferGroupId'),
      ),
    ).called(1);
  });

  test('un envío y una recepción de la misma plata se unen', () async {
    capture.captured = [nequiEnviada(), nubankRecibida()];
    when(() => accountsRepository.fetchAccounts()).thenAnswer(
      (_) async => [
        account(id: 'acc-nequi', packageName: 'com.nequi'),
        account(id: 'acc-nubank', packageName: 'com.nubank'),
      ],
    );

    final summary = await buildProcessor().run();

    expect(summary.created, 2);
    expect(summary.transfers, 1);
    verify(
      () => transactionsRepository.upsertDetectedTransaction(
        accountId: 'acc-nequi',
        amount: 2000,
        direction: MovementDirection.gasto,
        occurredAt: any(named: 'occurredAt'),
        externalRef: 'nequi-enviada',
        merchant: any(named: 'merchant'),
        cardLast4: any(named: 'cardLast4'),
        transferGroupId: 'grp-test',
      ),
    ).called(1);
    verify(
      () => transactionsRepository.upsertDetectedTransaction(
        accountId: 'acc-nubank',
        amount: 2000,
        direction: MovementDirection.ingreso,
        occurredAt: any(named: 'occurredAt'),
        externalRef: 'nubank-recibida',
        merchant: any(named: 'merchant'),
        cardLast4: any(named: 'cardLast4'),
        transferGroupId: 'grp-test',
      ),
    ).called(1);
  });

  test('los 4 ejemplos reales se procesan y se suben todos', () async {
    capture.captured = [
      nequiRecibida(),
      nequiEnviada(),
      nubankRecibida(),
      nubankEnviada(),
    ];
    when(() => accountsRepository.fetchAccounts()).thenAnswer(
      (_) async => [
        account(id: 'acc-nequi', packageName: 'com.nequi'),
        account(id: 'acc-nubank', packageName: 'com.nubank'),
      ],
    );

    final summary = await buildProcessor().run();

    expect(summary.created, 4);
    expect(summary.transfers, 2);
    expect(summary.pendingAccount, 0);
    expect(summary.ignored, 0);
  });

  test('procesar dos veces no duplica nada', () async {
    capture.captured = [nequiRecibida()];
    when(() => accountsRepository.fetchAccounts()).thenAnswer(
      (_) async => [account(id: 'acc-nequi', packageName: 'com.nequi')],
    );
    final processor = buildProcessor();

    final first = await processor.run();
    final second = await processor.run();

    expect(first.created, 1);
    expect(second.created, 0);
    verify(
      () => transactionsRepository.upsertDetectedTransaction(
        accountId: any(named: 'accountId'),
        amount: any(named: 'amount'),
        direction: any(named: 'direction'),
        occurredAt: any(named: 'occurredAt'),
        externalRef: any(named: 'externalRef'),
        merchant: any(named: 'merchant'),
        cardLast4: any(named: 'cardLast4'),
        transferGroupId: any(named: 'transferGroupId'),
      ),
    ).called(1);
  });

  test('si el upsert falla, no se marca procesada y se reintenta', () async {
    capture.captured = [nequiRecibida()];
    when(() => accountsRepository.fetchAccounts()).thenAnswer(
      (_) async => [account(id: 'acc-nequi', packageName: 'com.nequi')],
    );
    when(
      () => transactionsRepository.upsertDetectedTransaction(
        accountId: any(named: 'accountId'),
        amount: any(named: 'amount'),
        direction: any(named: 'direction'),
        occurredAt: any(named: 'occurredAt'),
        externalRef: any(named: 'externalRef'),
        merchant: any(named: 'merchant'),
        cardLast4: any(named: 'cardLast4'),
        transferGroupId: any(named: 'transferGroupId'),
      ),
    ).thenThrow(Exception('sin red'));
    final processor = buildProcessor();

    await expectLater(processor.run(), throwsA(isA<Exception>()));

    // Falló la subida: la notificación no quedó marcada como procesada.
    expect(processedStore.read(), isEmpty);

    // Al volver la red, la próxima pasada sí la sube.
    when(
      () => transactionsRepository.upsertDetectedTransaction(
        accountId: any(named: 'accountId'),
        amount: any(named: 'amount'),
        direction: any(named: 'direction'),
        occurredAt: any(named: 'occurredAt'),
        externalRef: any(named: 'externalRef'),
        merchant: any(named: 'merchant'),
        cardLast4: any(named: 'cardLast4'),
        transferGroupId: any(named: 'transferGroupId'),
      ),
    ).thenAnswer((_) async {});

    final after = await processor.run();

    expect(after.created, 1);
    expect(after.ignored, 0);
    expect(processedStore.read(), contains('nequi-recibida'));
  });

  test('sin cuenta asignada queda esperando y no se sube', () async {
    capture.captured = [nequiRecibida()];
    when(() => accountsRepository.fetchAccounts())
        .thenAnswer((_) async => const <Account>[]);
    final processor = buildProcessor();

    final summary = await processor.run();

    expect(summary.created, 0);
    expect(summary.pendingAccount, 1);
    verifyNever(
      () => transactionsRepository.upsertDetectedTransaction(
        accountId: any(named: 'accountId'),
        amount: any(named: 'amount'),
        direction: any(named: 'direction'),
        occurredAt: any(named: 'occurredAt'),
        externalRef: any(named: 'externalRef'),
        merchant: any(named: 'merchant'),
        cardLast4: any(named: 'cardLast4'),
        transferGroupId: any(named: 'transferGroupId'),
      ),
    );
    expect(pendingStore.read().single.notificationId, 'nequi-recibida');

    // Al asignarle la cuenta, la próxima pasada la sube.
    when(() => accountsRepository.fetchAccounts()).thenAnswer(
      (_) async => [account(id: 'acc-nequi', packageName: 'com.nequi')],
    );
    final after = await processor.run();

    expect(after.created, 1);
    expect(after.pendingAccount, 0);
    expect(pendingStore.read(), isEmpty);
  });

  test('una notificación que no se entiende se ignora', () async {
    capture.captured = [
      CapturedNotification(
        id: 'sin-monto',
        packageName: 'com.banco',
        appLabel: 'Banco',
        title: 'Bienvenido',
        text: 'Tu cuenta está lista para usar.',
        capturedAt: DateTime(2025, 5, 17, 8, 5),
      ),
    ];
    when(() => accountsRepository.fetchAccounts()).thenAnswer(
      (_) async => [account(id: 'acc-banco', packageName: 'com.banco')],
    );

    final summary = await buildProcessor().run();

    expect(summary.created, 0);
    expect(summary.ignored, 1);
    verifyNever(
      () => transactionsRepository.upsertDetectedTransaction(
        accountId: any(named: 'accountId'),
        amount: any(named: 'amount'),
        direction: any(named: 'direction'),
        occurredAt: any(named: 'occurredAt'),
        externalRef: any(named: 'externalRef'),
        merchant: any(named: 'merchant'),
        cardLast4: any(named: 'cardLast4'),
        transferGroupId: any(named: 'transferGroupId'),
      ),
    );
  });

  test('nunca sube el título ni el texto de la notificación', () async {
    capture.captured = [nequiRecibida(), nubankRecibida()];
    when(() => accountsRepository.fetchAccounts()).thenAnswer(
      (_) async => [
        account(id: 'acc-nequi', packageName: 'com.nequi'),
        account(id: 'acc-nubank', packageName: 'com.nubank'),
      ],
    );

    await buildProcessor().run();

    final capturedArgs = verify(
      () => transactionsRepository.upsertDetectedTransaction(
        accountId: captureAny(named: 'accountId'),
        amount: captureAny(named: 'amount'),
        direction: captureAny(named: 'direction'),
        occurredAt: captureAny(named: 'occurredAt'),
        externalRef: captureAny(named: 'externalRef'),
        merchant: captureAny(named: 'merchant'),
        cardLast4: captureAny(named: 'cardLast4'),
        transferGroupId: captureAny(named: 'transferGroupId'),
      ),
    ).captured;

    for (final value in capturedArgs) {
      if (value is String) {
        expect(value.contains('Entra a tu app'), isFalse);
        expect(value.contains('Te llegó dinero'), isFalse);
        expect(value.contains('Te enviaron plata'), isFalse);
      }
    }
  });
}
