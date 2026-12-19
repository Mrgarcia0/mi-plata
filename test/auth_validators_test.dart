import 'package:flutter_test/flutter_test.dart';

import 'package:mi_plata/features/auth/domain/auth_validators.dart';

void main() {
  group('AuthValidators.email', () {
    test('pide el correo cuando está vacío', () {
      expect(AuthValidators.email(null), 'Escribe tu correo.');
      expect(AuthValidators.email(''), 'Escribe tu correo.');
      expect(AuthValidators.email('   '), 'Escribe tu correo.');
    });

    test('rechaza correos mal formados', () {
      const invalidos = [
        'ana',
        'ana@',
        '@ejemplo.com',
        'ana@ejemplo',
        'ana ejemplo@ejemplo.com',
        'ana@@ejemplo.com',
      ];
      for (final correo in invalidos) {
        expect(AuthValidators.email(correo), isNotNull, reason: correo);
      }
    });

    test('acepta correos válidos', () {
      const validos = [
        'ana@ejemplo.com',
        'a.b+c@sub.ejemplo.co',
        '  ana@ejemplo.com  ',
      ];
      for (final correo in validos) {
        expect(AuthValidators.email(correo), isNull, reason: correo);
      }
    });
  });

  group('AuthValidators.code', () {
    test('pide el código cuando está vacío', () {
      expect(AuthValidators.code(null), 'Escribe el código de 6 dígitos.');
      expect(AuthValidators.code('  '), 'Escribe el código de 6 dígitos.');
    });

    test('rechaza códigos que no son 6 dígitos', () {
      const invalidos = ['1', '12345', '1234567', 'abc123', '12 345'];
      for (final codigo in invalidos) {
        expect(AuthValidators.code(codigo), isNotNull, reason: codigo);
      }
    });

    test('acepta códigos de 6 dígitos', () {
      expect(AuthValidators.code('000123'), isNull);
      expect(AuthValidators.code(' 123456 '), isNull);
    });
  });
}
