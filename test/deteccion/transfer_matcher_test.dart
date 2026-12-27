import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/deteccion/domain/name_match.dart';
import 'package:mi_plata/features/deteccion/domain/parsed_movement.dart';
import 'package:mi_plata/features/deteccion/domain/transfer_matcher.dart';

void main() {
  final base = DateTime(2025, 5, 17, 10);

  ParsedMovement sent({
    required String id,
    required String app,
    required DateTime at,
    int amount = 2000,
    String? counterparty,
  }) => ParsedMovement(
    kind: MovementKind.transferenciaEnviada,
    direction: MovementDirection.gasto,
    amount: amount,
    sourceApp: app,
    sourceLabel: app,
    postedAt: at,
    confidence: 0.9,
    notificationId: id,
    counterparty: counterparty,
  );

  ParsedMovement received({
    required String id,
    required String app,
    required DateTime at,
    int amount = 2000,
    String? counterparty,
  }) => ParsedMovement(
    kind: MovementKind.transferenciaRecibida,
    direction: MovementDirection.ingreso,
    amount: amount,
    sourceApp: app,
    sourceLabel: app,
    postedAt: at,
    confidence: 0.9,
    notificationId: id,
    counterparty: counterparty,
  );

  test('une una enviada de Nubank con una recibida de Nequi', () {
    final out = sent(id: 'out', app: 'com.nubank', at: base);
    final into = received(
      id: 'in',
      app: 'com.nequi',
      at: base.add(const Duration(seconds: 5)),
    );

    final result = const TransferMatcher().match([out, into]);

    expect(result.transfers, hasLength(1));
    expect(result.transfers.single.desde, out);
    expect(result.transfers.single.hacia, into);
    expect(result.transfers.single.monto, 2000);
    expect(result.remaining, isEmpty);
  });

  test('une una enviada de Nequi con una recibida de Nubank', () {
    final out = sent(id: 'out', app: 'com.nequi', at: base);
    final into = received(
      id: 'in',
      app: 'com.nubank',
      at: base.add(const Duration(seconds: 5)),
    );

    final result = const TransferMatcher().match([out, into]);

    expect(result.transfers, hasLength(1));
    expect(result.remaining, isEmpty);
  });

  test('no une montos distintos', () {
    final out = sent(id: 'out', app: 'com.nubank', at: base);
    final into = received(id: 'in', app: 'com.nequi', at: base, amount: 3000);

    final result = const TransferMatcher().match([out, into]);

    expect(result.transfers, isEmpty);
    expect(result.remaining, hasLength(2));
  });

  test('no une si pasan más de 10 minutos', () {
    final out = sent(id: 'out', app: 'com.nubank', at: base);
    final into = received(
      id: 'in',
      app: 'com.nequi',
      at: base.add(const Duration(minutes: 11)),
    );

    final result = const TransferMatcher().match([out, into]);

    expect(result.transfers, isEmpty);
  });

  test('no une dos transferencias de la misma app', () {
    final out = sent(id: 'out', app: 'com.nubank', at: base);
    final into = received(id: 'in', app: 'com.nubank', at: base);

    final result = const TransferMatcher().match([out, into]);

    expect(result.transfers, isEmpty);
  });

  test('sube la confianza si la contraparte es el usuario (enmascarado)', () {
    final out = sent(
      id: 'out',
      app: 'com.nubank',
      at: base,
      counterparty: 'JUA*** PER*** GOM***',
    );
    final into = received(
      id: 'in',
      app: 'com.nequi',
      at: base.add(const Duration(seconds: 5)),
    );

    final result = const TransferMatcher().match([
      out,
      into,
    ], userName: 'JUAN PEREZ GOMEZ');

    expect(result.transfers.single.desde.confidence, 1.0);
    expect(result.transfers.single.hacia.confidence, 1.0);
  });

  test('no sube la confianza si la contraparte es otra persona', () {
    final out = sent(
      id: 'out',
      app: 'com.nubank',
      at: base,
      counterparty: 'MAR*** RUI***',
    );
    final into = received(
      id: 'in',
      app: 'com.nequi',
      at: base.add(const Duration(seconds: 5)),
    );

    final result = const TransferMatcher().match([
      out,
      into,
    ], userName: 'JUAN PEREZ GOMEZ');

    expect(result.transfers.single.desde.confidence, 0.9);
    expect(result.transfers.single.hacia.confidence, 0.9);
  });

  group('nameMatchesCounterparty', () {
    test('acepta el nombre completo', () {
      expect(
        nameMatchesCounterparty('JUAN PEREZ GOMEZ', 'JUAN PEREZ GOMEZ'),
        isTrue,
      );
    });

    test('acepta el nombre enmascarado', () {
      expect(
        nameMatchesCounterparty('JUAN PEREZ GOMEZ', 'JUA*** PER*** GOM***'),
        isTrue,
      );
    });

    test('rechaza otro nombre', () {
      expect(
        nameMatchesCounterparty('JUAN PEREZ GOMEZ', 'MAR*** RUI***'),
        isFalse,
      );
    });

    test('rechaza cuando no hay contraparte', () {
      expect(nameMatchesCounterparty('JUAN PEREZ GOMEZ', null), isFalse);
    });
  });
}
