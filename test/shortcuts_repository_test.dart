import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/features/atajos/application/shortcuts_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/supabase_test_support.dart';

void main() {
  late MockSupabaseGateway gateway;
  late SupabaseShortcutsRepository repository;

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() {
    gateway = MockSupabaseGateway();
    repository = SupabaseShortcutsRepository(gateway);
  });

  group('fetchShortcuts', () {
    test(
      'solo trae los no borrados y los ordena por position y nombre',
      () async {
        when(
          () => gateway.select(
            'shortcuts',
            onlyNotDeleted: true,
            orderBy: 'position',
            ascending: true,
          ),
        ).thenAnswer(
          (_) async => [
            shortcutRow(id: 'b', name: 'Bus', position: 1),
            shortcutRow(id: 'c'),
            shortcutRow(id: 'a', name: 'Almuerzo'),
            shortcutRow(id: 'i', name: 'Salario', direction: 'ingreso'),
          ],
        );

        final shortcuts = await repository.fetchShortcuts(
          MovementDirection.gasto,
        );

        expect(shortcuts.map((shortcut) => shortcut.id), ['a', 'c', 'b']);
        verify(
          () => gateway.select(
            'shortcuts',
            onlyNotDeleted: true,
            orderBy: 'position',
            ascending: true,
          ),
        ).called(1);
      },
    );

    test('traduce un error de Supabase a un DataException', () async {
      when(
        () => gateway.select(
          'shortcuts',
          onlyNotDeleted: true,
          orderBy: 'position',
          ascending: true,
        ),
      ).thenThrow(const PostgrestException(message: 'boom'));

      expect(
        () => repository.fetchShortcuts(MovementDirection.gasto),
        throwsA(isA<DataException>()),
      );
    });
  });

  group('createShortcut', () {
    test('guarda todos los campos y devuelve el atajo creado', () async {
      when(() => gateway.insertSingle('shortcuts', any()))
          .thenAnswer((_) async => shortcutRow(id: 'sc-9'));

      final shortcut = await repository.createShortcut(
        name: 'Café',
        direction: MovementDirection.gasto,
        amount: 3500,
        categoryId: 'cat-1',
        accountId: 'acc-1',
        icon: 'coffee',
        position: 2,
      );

      final values =
          verify(() => gateway.insertSingle('shortcuts', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values['name'], 'Café');
      expect(values['direction'], 'gasto');
      expect(values['amount'], 3500);
      expect(values['category_id'], 'cat-1');
      expect(values['account_id'], 'acc-1');
      expect(values['icon'], 'coffee');
      expect(values['position'], 2);
      expect(shortcut.id, 'sc-9');
    });

    test('un atajo de monto variable guarda amount en null', () async {
      when(() => gateway.insertSingle('shortcuts', any()))
          .thenAnswer((_) async => shortcutRow(amount: null));

      await repository.createShortcut(
        name: 'Lo de siempre',
        direction: MovementDirection.ingreso,
      );

      final values =
          verify(() => gateway.insertSingle('shortcuts', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values['amount'], isNull);
      expect(values['direction'], 'ingreso');
    });
  });

  group('updateShortcut', () {
    test('actualiza por id y no toca position', () async {
      when(() => gateway.updateSingle('shortcuts', 'sc-1', any()))
          .thenAnswer((_) async => shortcutRow());

      await repository.updateShortcut(
        id: 'sc-1',
        name: 'Café con leche',
        direction: MovementDirection.gasto,
        amount: 4000,
      );

      final values =
          verify(() => gateway.updateSingle('shortcuts', 'sc-1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values['name'], 'Café con leche');
      expect(values['amount'], 4000);
      expect(values.containsKey('position'), isFalse);
    });
  });

  group('deleteShortcut', () {
    test('hace borrado suave: guarda deleted_at, nunca borra', () async {
      when(() => gateway.updateById('shortcuts', 'sc-1', any()))
          .thenAnswer((_) async {});

      await repository.deleteShortcut('sc-1');

      final values =
          verify(() => gateway.updateById('shortcuts', 'sc-1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values.keys, contains('deleted_at'));
      expect(values['deleted_at'], isA<String>());
    });
  });

  group('reorder', () {
    test('deja cada id en la posición que ocupa en la lista', () async {
      when(() => gateway.updateById('shortcuts', any(), any()))
          .thenAnswer((_) async {});

      await repository.reorder(['c', 'a', 'b']);

      final calls = verify(
        () => gateway.updateById('shortcuts', captureAny(), captureAny()),
      ).captured;
      // Cada llamada captura dos argumentos: el id y los valores.
      expect(calls[0], 'c');
      expect((calls[1] as Map<String, dynamic>)['position'], 0);
      expect(calls[2], 'a');
      expect((calls[3] as Map<String, dynamic>)['position'], 1);
      expect(calls[4], 'b');
      expect((calls[5] as Map<String, dynamic>)['position'], 2);
    });
  });

  group('registerUse', () {
    test('suma uno a use_count y actualiza last_used_at', () async {
      when(
        () => gateway.select(
          'shortcuts',
          onlyNotDeleted: true,
          orderBy: 'position',
          ascending: true,
        ),
      ).thenAnswer(
        (_) async => [shortcutRow(useCount: 4), shortcutRow(id: 'sc-2')],
      );
      when(() => gateway.updateById('shortcuts', any(), any()))
          .thenAnswer((_) async {});

      await repository.registerUse('sc-1');

      final values =
          verify(() => gateway.updateById('shortcuts', 'sc-1', captureAny()))
                  .captured
                  .single
              as Map<String, dynamic>;
      expect(values['use_count'], 5);
      expect(values['last_used_at'], isA<String>());
    });

    test('si el atajo no existe lanza DataException', () async {
      when(
        () => gateway.select(
          'shortcuts',
          onlyNotDeleted: true,
          orderBy: 'position',
          ascending: true,
        ),
      ).thenAnswer((_) async => [shortcutRow(id: 'sc-2')]);

      expect(
        () => repository.registerUse('sc-1'),
        throwsA(isA<DataException>()),
      );
    });
  });
}
