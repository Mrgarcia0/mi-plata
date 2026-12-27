import 'package:mi_plata/core/data/supabase_gateway.dart';
import 'package:mocktail/mocktail.dart';

/// Doble de prueba del gateway de Supabase. No toca la red.
///
/// Se usa para probar los repositorios: se le indica qué devolver con `when`
/// y se comprueba cómo se le llamó con `verify`.
class MockSupabaseGateway extends Mock implements SupabaseGateway;

/// Fila de la tabla `accounts` como la devuelve Supabase.
Map<String, dynamic> accountRow({
  String id = 'acc-1',
  String userId = 'u-1',
  String name = 'Ahorros del banco',
  String kind = 'ahorros',
  String? institution,
  String? last4,
  int openingBalance = 0,
  bool archived = false,
  String? notificationPackage,
}) => {
  'id': id,
  'user_id': userId,
  'name': name,
  'kind': kind,
  'institution': institution,
  'last4': last4,
  'opening_balance': openingBalance,
  'archived': archived,
  'notification_package': notificationPackage,
};

/// Fila de la vista `account_balances`.
Map<String, dynamic> accountBalanceRow({
  String accountId = 'acc-1',
  String userId = 'u-1',
  String name = 'Ahorros del banco',
  int balance = 0,
}) => {
  'account_id': accountId,
  'user_id': userId,
  'name': name,
  'balance': balance,
};

/// Fila de la tabla `transactions` como la devuelve Supabase.
Map<String, dynamic> transactionRow({
  String id = 'tx-1',
  String userId = 'u-1',
  String accountId = 'acc-1',
  int amount = 1000,
  String direction = 'gasto',
  String occurredAt = '2026-12-22T15:00:00.000Z',
  String? categoryId,
  String? merchant,
  String? note,
  String source = 'manual',
  String status = 'confirmado',
  String? externalRef,
  String? transferGroupId,
  String? cardLast4,
}) => {
  'id': id,
  'user_id': userId,
  'account_id': accountId,
  'amount': amount,
  'direction': direction,
  'occurred_at': occurredAt,
  'category_id': categoryId,
  'merchant': merchant,
  'note': note,
  'source': source,
  'status': status,
  'external_ref': externalRef,
  'transfer_group_id': transferGroupId,
  'card_last4': cardLast4,
};

/// Fila de la tabla `categories`.
Map<String, dynamic> categoryRow({
  String id = 'cat-1',
  String userId = 'u-1',
  String name = 'Comida',
  String kind = 'gasto',
  String? icon,
  String? color,
  String? parentId,
  bool archived = false,
}) => {
  'id': id,
  'user_id': userId,
  'name': name,
  'kind': kind,
  'icon': icon,
  'color': color,
  'parent_id': parentId,
  'archived': archived,
};

/// Fila de la tabla `shortcuts` como la devuelve Supabase.
Map<String, dynamic> shortcutRow({
  String id = 'sc-1',
  String userId = 'u-1',
  String name = 'Café',
  String direction = 'gasto',
  int? amount = 3500,
  String? categoryId,
  String? accountId = 'acc-1',
  String? icon,
  int position = 0,
  int useCount = 0,
  String? lastUsedAt,
}) => {
  'id': id,
  'user_id': userId,
  'name': name,
  'direction': direction,
  'amount': amount,
  'category_id': categoryId,
  'account_id': accountId,
  'icon': icon,
  'position': position,
  'use_count': useCount,
  'last_used_at': lastUsedAt,
};
