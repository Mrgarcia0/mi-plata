import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mi_plata/app/theme/app_accent.dart';
import 'package:mi_plata/app/theme/app_theme.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/cuentas/domain/account.dart';
import 'package:mi_plata/features/deteccion/application/deteccion_providers.dart';
import 'package:mi_plata/features/deteccion/application/detection_providers.dart';
import 'package:mi_plata/features/deteccion/domain/installed_app.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';
import 'package:mi_plata/features/deteccion/presentation/app_accounts_section.dart';
import 'package:mocktail/mocktail.dart';

import '../support/deteccion_test_support.dart';

/// Controlador de movimientos esperando cuenta con una lista fija.
class _FakePendingMovements extends PendingMovementsController {
  new(this._items);

  final List<ParsedMovement> _items;

  @override
  List<ParsedMovement> build() => _items;
}

Account _account({
  required String id,
  required String name,
  String? notificationPackage,
  String? last4,
}) => Account(
  id: id,
  userId: 'u-1',
  name: name,
  kind: AccountKind.ahorros,
  notificationPackage: notificationPackage,
  last4: last4,
);

ParsedMovement _waiting(String sourceApp) => ParsedMovement(
  kind: MovementKind.compra,
  direction: MovementDirection.gasto,
  amount: 2000,
  sourceApp: sourceApp,
  sourceLabel: sourceApp,
  postedAt: DateTime(2025, 5, 17),
  confidence: 1,
  notificationId: 'n-$sourceApp',
);

void main() {
  late MockAccountsRepository accountsRepository;

  setUp(() {
    accountsRepository = MockAccountsRepository();
    when(() => accountsRepository.setNotificationPackage(any(), any()))
        .thenAnswer((_) async {});
  });

  Future<void> pumpSection(
    WidgetTester tester, {
    List<String> allowed = const [],
    List<InstalledApp> apps = const [],
    List<Account> accounts = const [],
    List<ParsedMovement> waiting = const [],
    Brightness brightness = Brightness.light,
    VoidCallback? onAssigned,
  }) async {
    when(() => accountsRepository.fetchAccounts())
        .thenAnswer((_) async => accounts);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationCaptureServiceProvider.overrideWithValue(
            FakeNotificationCaptureService(allowed: allowed, apps: apps),
          ),
          accountsRepositoryProvider.overrideWithValue(accountsRepository),
          pendingMovementsProvider.overrideWith(
            () => _FakePendingMovements(waiting),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            accent: defaultAccentColor,
            brightness: brightness,
          ),
          home: Scaffold(
            body: AppAccountsSection(onAssigned: onAssigned ?? () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('no muestra la sección si no hay apps elegidas', (tester) async {
    await pumpSection(tester);

    expect(find.text('¿A qué cuenta va cada app?'), findsNothing);
  });

  testWidgets('muestra cada app y cuántos movimientos esperan', (tester) async {
    await pumpSection(
      tester,
      allowed: ['com.nequi'],
      apps: const [InstalledApp(packageName: 'com.nequi', label: 'Nequi')],
      accounts: [_account(id: 'acc-1', name: 'Ahorros')],
      waiting: [_waiting('com.nequi')],
    );

    expect(find.text('¿A qué cuenta va cada app?'), findsOneWidget);
    expect(find.text('Nequi'), findsOneWidget);
    expect(find.text('1 esperando'), findsOneWidget);
    expect(find.text('Elegir cuenta'), findsOneWidget);
  });

  testWidgets('al elegir una cuenta la asigna y avisa para reprocesar', (
    tester,
  ) async {
    var assignedCount = 0;

    await pumpSection(
      tester,
      allowed: ['com.nequi'],
      apps: const [InstalledApp(packageName: 'com.nequi', label: 'Nequi')],
      accounts: [_account(id: 'acc-1', name: 'Ahorros')],
      onAssigned: () => assignedCount++,
    );

    await tester.tap(find.text('Nequi'));
    await tester.pumpAndSettle();

    expect(find.text('¿A qué cuenta va Nequi?'), findsOneWidget);

    await tester.tap(find.text('Ahorros'));
    await tester.pumpAndSettle();

    verify(
      () => accountsRepository.setNotificationPackage('acc-1', 'com.nequi'),
    ).called(1);
    expect(assignedCount, 1);
  });

  testWidgets('explica cómo se distinguen varias cuentas de la misma app', (
    tester,
  ) async {
    await pumpSection(
      tester,
      allowed: ['com.nequi'],
      apps: const [InstalledApp(packageName: 'com.nequi', label: 'Nequi')],
      accounts: [
        _account(
          id: 'acc-1',
          name: 'Nequi Ahorros',
          notificationPackage: 'com.nequi',
          last4: '1111',
        ),
        _account(
          id: 'acc-2',
          name: 'Nequi Corriente',
          notificationPackage: 'com.nequi',
          last4: '2222',
        ),
      ],
    );

    expect(
      find.text('Se distinguen por los últimos 4 dígitos de cada cuenta.'),
      findsOneWidget,
    );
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

          await pumpSection(
            tester,
            allowed: ['com.nequi'],
            apps: const [
              InstalledApp(packageName: 'com.nequi', label: 'Nequi'),
            ],
            accounts: [
              _account(
                id: 'acc-1',
                name: 'Ahorros del banco',
                notificationPackage: 'com.nequi',
                last4: '1111',
              ),
              _account(
                id: 'acc-2',
                name: 'Cuenta corriente principal',
                notificationPackage: 'com.nequi',
                last4: '2222',
              ),
            ],
            waiting: [_waiting('com.nequi'), _waiting('com.nequi')],
            brightness: brightness,
          );

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
