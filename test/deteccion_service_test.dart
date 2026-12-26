import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/features/deteccion/application/notification_capture_service.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(notificationChannelName);
  late List<MethodCall> calls;
  final service = MethodChannelNotificationCaptureService();

  void mockHandler(Future<Object?> Function(MethodCall call) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, handler);
  }

  setUp(() => calls = <MethodCall>[]);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('isPermissionGranted devuelve lo que responde Android', () async {
    mockHandler((call) async {
      calls.add(call);
      return true;
    });

    expect(await service.isPermissionGranted(), isTrue);
    expect(calls.single.method, 'isPermissionGranted');
  });

  test('isPermissionGranted es false si Android no responde nada', () async {
    mockHandler((call) async => null);

    expect(await service.isPermissionGranted(), isFalse);
  });

  test('openPermissionSettings llama al canal', () async {
    mockHandler((call) async {
      calls.add(call);
      return null;
    });

    await service.openPermissionSettings();

    expect(calls.single.method, 'openPermissionSettings');
  });

  test('getLaunchableApps mapea la lista de apps', () async {
    mockHandler(
      (call) async => <Object?>[
        {'packageName': 'com.bancolombia', 'label': 'Bancolombia'},
        {'packageName': 'com.nequi', 'label': 'Nequi'},
      ],
    );

    final apps = await service.getLaunchableApps();

    expect(apps, hasLength(2));
    expect(apps.first.packageName, 'com.bancolombia');
    expect(apps.first.label, 'Bancolombia');
    expect(apps.last.label, 'Nequi');
  });

  test('getAllowedPackages devuelve los paquetes guardados', () async {
    mockHandler((call) async => <String>['com.nequi', 'com.daviplata']);

    expect(await service.getAllowedPackages(), ['com.nequi', 'com.daviplata']);
  });

  test('setAllowedPackages manda los paquetes como argumento', () async {
    mockHandler((call) async {
      calls.add(call);
      return null;
    });

    await service.setAllowedPackages(['com.nequi', 'com.daviplata']);

    final call = calls.single;
    expect(call.method, 'setAllowedPackages');
    expect(call.arguments, {
      'packages': ['com.nequi', 'com.daviplata'],
    });
  });

  test('getCaptured mapea las entradas con su fecha', () async {
    mockHandler(
      (call) async => <Object?>[
        {
          'id': 'n1',
          'packageName': 'com.nequi',
          'appLabel': 'Nequi',
          'title': 'Compraste',
          'text': 'Pagaste 50.000',
          'bigText': null,
          'postTime': 1730000000000,
        },
      ],
    );

    final captured = await service.getCaptured();

    expect(captured, hasLength(1));
    expect(captured.single.id, 'n1');
    expect(captured.single.appLabel, 'Nequi');
    expect(captured.single.fullText, 'Pagaste 50.000');
    expect(captured.single.capturedAt.millisecondsSinceEpoch, 1730000000000);
  });

  test('clearCaptured llama al canal', () async {
    mockHandler((call) async {
      calls.add(call);
      return null;
    });

    await service.clearCaptured();

    expect(calls.single.method, 'clearCaptured');
  });
}
