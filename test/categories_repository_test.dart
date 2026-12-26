import 'package:flutter_test/flutter_test.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/categorias/application/categories_repository.dart';
import 'package:mocktail/mocktail.dart';

import 'support/supabase_test_support.dart';

void main() {
  late MockSupabaseGateway gateway;
  late SupabaseCategoriesRepository repository;

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() {
    gateway = MockSupabaseGateway();
    repository = SupabaseCategoriesRepository(gateway);
  });

  test('fetchCategories pide solo las no borradas y las mapea', () async {
    when(
      () => gateway.select(
        'categories',
        onlyNotDeleted: true,
        orderBy: 'name',
        ascending: true,
      ),
    ).thenAnswer(
      (_) async => [
        categoryRow(id: 'c1'),
        categoryRow(id: 'c2', name: 'Salario', kind: 'ingreso'),
      ],
    );

    final categories = await repository.fetchCategories();

    expect(categories.map((category) => category.name), ['Comida', 'Salario']);
    expect(categories.first.kind, MovementDirection.gasto);
    expect(categories.last.kind, MovementDirection.ingreso);
    verify(
      () => gateway.select(
        'categories',
        onlyNotDeleted: true,
        orderBy: 'name',
        ascending: true,
      ),
    ).called(1);
  });
}
