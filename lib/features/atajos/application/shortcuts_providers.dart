import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mi_plata/core/domain/movement_direction.dart';
import 'package:mi_plata/features/atajos/application/shortcuts_repository.dart';
import 'package:mi_plata/features/atajos/application/use_shortcut.dart';
import 'package:mi_plata/features/atajos/domain/shortcut.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repositorio de atajos. En las pruebas se sobreescribe con uno falso.
final shortcutsRepositoryProvider = Provider<ShortcutsRepository>(
  (ref) => SupabaseShortcutsRepository(
    SupabaseClientGateway(Supabase.instance.client),
  ),
);

/// El caso de uso "usar un atajo".
final useShortcutProvider = Provider<UseShortcut>(
  (ref) => UseShortcut(
    transactions: ref.watch(transactionsRepositoryProvider),
    shortcuts: ref.watch(shortcutsRepositoryProvider),
  ),
);

/// Lista y modifica los atajos del usuario.
class ShortcutsController extends AsyncNotifier<List<Shortcut>> {
  @override
  Future<List<Shortcut>> build() async {
    final repository = ref.watch(shortcutsRepositoryProvider);
    final gastos = await repository.fetchShortcuts(MovementDirection.gasto);
    final ingresos = await repository.fetchShortcuts(MovementDirection.ingreso);
    return [...gastos, ...ingresos];
  }

  /// Crea un atajo y refresca la lista.
  Future<void> create({
    required String name,
    required MovementDirection direction,
    int? amount,
    String? categoryId,
    String? accountId,
    String? icon,
    int position = 0,
  }) async {
    await ref
        .read(shortcutsRepositoryProvider)
        .createShortcut(
          name: name,
          direction: direction,
          amount: amount,
          categoryId: categoryId,
          accountId: accountId,
          icon: icon,
          position: position,
        );
    _refresh();
  }

  /// Edita un atajo y refresca la lista.
  Future<void> edit({
    required String id,
    required String name,
    required MovementDirection direction,
    int? amount,
    String? categoryId,
    String? accountId,
    String? icon,
  }) async {
    await ref
        .read(shortcutsRepositoryProvider)
        .updateShortcut(
          id: id,
          name: name,
          direction: direction,
          amount: amount,
          categoryId: categoryId,
          accountId: accountId,
          icon: icon,
        );
    _refresh();
  }

  /// Borra un atajo de forma suave y refresca la lista.
  Future<void> remove(String id) async {
    await ref.read(shortcutsRepositoryProvider).deleteShortcut(id);
    _refresh();
  }

  /// Guarda el nuevo orden de los atajos y refresca la lista.
  Future<void> reorder(List<String> ids) async {
    await ref.read(shortcutsRepositoryProvider).reorder(ids);
    _refresh();
  }

  /// Anota que se usó un atajo sin crear un movimiento.
  ///
  /// Es el caso de un atajo de monto variable (o de "anotar con otro monto"):
  /// el movimiento se crea con el monto escrito y aquí solo se registra el uso.
  Future<void> registerUse(String id) async {
    await ref.read(shortcutsRepositoryProvider).registerUse(id);
    _refresh();
  }

  /// Usa un atajo y refresca atajos, movimientos y saldos.
  ///
  /// Devuelve el id de la transacción creada (o `null` si el monto es
  /// variable), para poder ofrecer "Deshacer".
  Future<String?> use(Shortcut shortcut) async {
    final transactionId = await ref.read(useShortcutProvider)(shortcut);
    if (transactionId != null) {
      ref
        ..invalidate(transactionsProvider)
        ..invalidate(accountBalancesProvider);
    }
    _refresh();
    return transactionId;
  }

  void _refresh() => ref.invalidateSelf();
}

/// Los atajos del usuario (de las dos direcciones).
final shortcutsProvider =
    AsyncNotifierProvider<ShortcutsController, List<Shortcut>>(
      ShortcutsController.new,
    );

/// Los atajos activos de una dirección.
final Provider<List<Shortcut>> Function(MovementDirection)
shortcutsByDirectionProvider =
    Provider.family<List<Shortcut>, MovementDirection>((ref, direction) {
      final shortcuts =
          ref.watch(shortcutsProvider).value ?? const <Shortcut>[];
      return shortcuts
          .where((shortcut) => shortcut.direction == direction)
          .toList();
    }).call;
