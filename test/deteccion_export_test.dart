import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/features/deteccion/domain/captured_export.dart';
import 'package:mi_plata/features/deteccion/domain/captured_notification.dart';

void main() {
  test('arma una entrada por notificación, con su separador', () {
    final entries = [
      CapturedNotification(
        id: 'n1',
        packageName: 'com.nequi',
        appLabel: 'Nequi',
        title: 'Compraste',
        text: 'Pagaste 50.000 en Éxito',
        capturedAt: DateTime(2025, 5, 17, 8, 5),
      ),
      CapturedNotification(
        id: 'n2',
        packageName: 'com.daviplata',
        appLabel: 'Daviplata',
        title: 'Recibiste',
        text: 'Te llegaron 120.000',
        capturedAt: DateTime(2025, 5, 18, 14, 30),
      ),
    ];

    expect(
      buildCapturedCopyText(entries),
      '[Nequi] [17 de mayo de 2025 08:05]\n'
      'Compraste\n'
      'Pagaste 50.000 en Éxito\n'
      '---\n'
      '[Daviplata] [18 de mayo de 2025 14:30]\n'
      'Recibiste\n'
      'Te llegaron 120.000\n'
      '---\n',
    );
  });

  test('usa el bigText cuando la app lo manda', () {
    final entry = CapturedNotification(
      id: 'n1',
      packageName: 'com.nequi',
      appLabel: 'Nequi',
      text: 'Corto',
      bigText: 'Texto largo completo',
      capturedAt: DateTime(2025, 5, 17, 8, 5),
    );

    expect(
      buildCapturedCopyText([entry]),
      '[Nequi] [17 de mayo de 2025 08:05]\n'
      '\n'
      'Texto largo completo\n'
      '---\n',
    );
  });

  test('sin entradas devuelve texto vacío', () {
    expect(buildCapturedCopyText(const []), '');
  });
}
