import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mi_plata/app/router.dart';
import 'package:mi_plata/core/errors/data_exception.dart';
import 'package:mi_plata/core/widgets/error_retry_view.dart';
import 'package:mi_plata/features/categorias/application/categories_providers.dart';
import 'package:mi_plata/features/categorias/domain/category.dart';
import 'package:mi_plata/features/cuentas/application/accounts_providers.dart';
import 'package:mi_plata/features/movimientos/application/transactions_providers.dart';
import 'package:mi_plata/features/movimientos/domain/pending_item.dart';
import 'package:mi_plata/features/movimientos/presentation/anotar/anotar_args.dart';
import 'package:mi_plata/features/movimientos/presentation/confirmar/confirmar_widgets.dart';

/// Confirma los movimientos detectados, uno por uno.
class ConfirmarScreen extends ConsumerWidget {
  const new({this.startId, super.key});

  /// Id del movimiento (o del grupo) por el que se empieza, cuando se abrió
  /// desde una fila en particular.
  final String? startId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingTransactionsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar')),
      body: pendingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          debugPrint('No se pudieron cargar los pendientes: $error');
          return ErrorRetryView(
            error: error,
            onRetry: () => ref.invalidate(pendingTransactionsProvider),
          );
        },
        data: (pending) =>
            _ConfirmarFlow(initialPending: pending, startId: startId),
      ),
    );
  }
}

/// Recorre la cola de pendientes: muestra uno, lo confirma o lo descarta y
/// pasa al siguiente.
class _ConfirmarFlow extends ConsumerStatefulWidget {
  const new({required this.initialPending, this.startId});

  /// Los pendientes que había al abrir la pantalla.
  final List<PendingItem> initialPending;

  /// Id por el que se empieza, si se abrió desde una fila.
  final String? startId;

  @override
  ConsumerState<_ConfirmarFlow> createState() => _ConfirmarFlowState();
}

class _ConfirmarFlowState extends ConsumerState<_ConfirmarFlow> {
  late final List<PendingItem> _queue;
  late int _index;
  String? _categoryId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _queue = widget.initialPending;
    _index = _startIndex();
  }

  int _startIndex() {
    final startId = widget.startId;
    if (startId == null) {
      return 0;
    }
    final found = _queue.indexWhere((item) => _matches(item, startId));
    return found < 0 ? 0 : found;
  }

  static bool _matches(PendingItem item, String id) =>
      item.movement.id == id || item.transferGroupId == id;

  PendingItem? get _current =>
      _index >= 0 && _index < _queue.length ? _queue[_index] : null;

  /// La categoría sugerida para [item], solo si es una categoría elegible.
  String? _suggestionFor(PendingItem? item) {
    if (item == null || item.isTransfer) {
      return null;
    }
    final merchant = item.movement.merchant?.trim();
    if (merchant == null || merchant.isEmpty) {
      return null;
    }
    final suggested = ref.read(categorySuggestionProvider(merchant));
    if (suggested == null) {
      return null;
    }
    final categories = ref.read(
      categoriesByDirectionProvider(item.movement.direction),
    );
    return categories.any((category) => category.id == suggested)
        ? suggested
        : null;
  }

  /// La categoría elegida para [item]: la que tocó el usuario o, si no, la
  /// sugerida por el comercio.
  String? _selectedCategoryFor(PendingItem item) =>
      _categoryId ?? _suggestionFor(item);

  void _goToNext() {
    setState(() {
      _index += 1;
      _busy = false;
      _categoryId = null;
    });
  }

  Future<void> _confirm(PendingItem item) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final controller = ref.read(transactionsProvider.notifier);
    try {
      if (item.isTransfer) {
        await controller.confirmPending(groupId: item.transferGroupId);
      } else {
        await controller.confirmPending(
          id: item.movement.id,
          categoryId: _selectedCategoryFor(item),
          accountId: item.movement.accountId,
        );
      }
      if (mounted) {
        _goToNext();
      }
    } on Object catch (error) {
      _fail(error);
    }
  }

  Future<void> _discard(PendingItem item) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final controller = ref.read(transactionsProvider.notifier);
    try {
      if (item.isTransfer) {
        await controller.discardPending(groupId: item.transferGroupId);
      } else {
        await controller.discardPending(id: item.movement.id);
      }
      if (mounted) {
        _goToNext();
      }
    } on Object catch (error) {
      _fail(error);
    }
  }

  /// Abre Anotar en modo edición; si se guarda, el movimiento queda confirmado
  /// y se pasa al siguiente.
  Future<void> _editAmount(PendingItem item) async {
    final saved = await context.push<bool>(
      AppRoutes.anotar,
      extra: AnotarArgs(transaction: item.movement, confirmOnSave: true),
    );
    if (!mounted) {
      return;
    }
    if (saved ?? false) {
      _goToNext();
    }
  }

  void _fail(Object error) {
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(messageForError(error))));
  }

  @override
  Widget build(BuildContext context) {
    final item = _current;
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final names = {for (final account in accounts) account.id: account.name};
    String accountNameOf(String id) => names[id] ?? 'Sin cuenta';

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: item == null
          ? AllDoneView(
              key: const ValueKey('done'),
              onGoHome: () => context.go(AppRoutes.inicio),
            )
          : _page(item, accountNameOf),
    );
  }

  Widget _page(PendingItem item, String Function(String) accountNameOf) {
    final movement = item.movement;
    final suggestedId = _suggestionFor(item);
    final allCategories = ref.watch(
      categoriesByDirectionProvider(movement.direction),
    );
    final categories = orderCategoriesWithSuggestion(
      allCategories,
      suggestedId,
    );
    final suggestion = _suggestionRecord(
      suggestedId,
      allCategories,
      movement.merchant,
    );

    return ConfirmPage(
      key: ValueKey('pending-$_index'),
      item: item,
      index: _index,
      total: _queue.length,
      accountNameOf: accountNameOf,
      categories: categories,
      selectedCategoryId: _categoryId ?? suggestedId,
      suggestion: suggestion,
      busy: _busy,
      onSelectCategory: (id) => setState(() => _categoryId = id),
      onConfirm: () => unawaited(_confirm(item)),
      onDiscard: () => unawaited(_discard(item)),
      onEditAmount: () => unawaited(_editAmount(item)),
    );
  }

  CategorySuggestion? _suggestionRecord(
    String? suggestedId,
    List<Category> categories,
    String? merchant,
  ) {
    final name = merchant?.trim();
    if (suggestedId == null || name == null || name.isEmpty) {
      return null;
    }
    final matches = categories
        .where((category) => category.id == suggestedId)
        .toList();
    if (matches.isEmpty) {
      return null;
    }
    return (merchant: name, categoryName: matches.first.name);
  }
}
