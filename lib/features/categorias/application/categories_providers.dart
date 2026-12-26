import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/categorias/application/categories_repository.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repositorio de categorías. En las pruebas se sobreescribe con uno falso.
final categoriesRepositoryProvider = Provider<CategoriesRepository>(
  (ref) => SupabaseCategoriesRepository(
    SupabaseClientGateway(Supabase.instance.client),
  ),
);

/// Lista las categorías del usuario.
class CategoriesController extends AsyncNotifier<List<Category>> {
  @override
  Future<List<Category>> build() =>
      ref.watch(categoriesRepositoryProvider).fetchCategories();
}

/// Las categorías del usuario.
final categoriesProvider =
    AsyncNotifierProvider<CategoriesController, List<Category>>(
      CategoriesController.new,
    );

/// Las categorías activas de una dirección (para el registro rápido).
final Provider<List<Category>> Function(MovementDirection)
categoriesByDirectionProvider =
    Provider.family<List<Category>, MovementDirection>((ref, direction) {
      final categories =
          ref.watch(categoriesProvider).value ?? const <Category>[];
      return categories
          .where((category) => category.kind == direction && !category.archived)
          .toList();
    }).call;
