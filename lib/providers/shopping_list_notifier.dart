import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/providers/data_change_bus.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

class ShoppingListState {
  const ShoppingListState({
    this.lists = const [],
    this.itemsByListId = const {},
    this.loadedItemListIds = const {},
    this.hasLoadedLists = false,
    this.isLoading = false,
    this.error,
  });

  final List<ShoppingList> lists;
  final Map<int, List<ShoppingListItem>> itemsByListId;
  final Set<int> loadedItemListIds;
  final bool hasLoadedLists;
  final bool isLoading;
  final String? error;

  List<ShoppingList> get activeLists =>
      lists.where((l) => !l.isArchived).toList();

  List<ShoppingList> get archivedLists =>
      lists.where((l) => l.isArchived).toList();

  ShoppingList? listById(int id) {
    for (final l in lists) {
      if (l.id == id) return l;
    }
    return null;
  }

  ShoppingListState copyWith({
    List<ShoppingList>? lists,
    Map<int, List<ShoppingListItem>>? itemsByListId,
    Set<int>? loadedItemListIds,
    bool? hasLoadedLists,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) => ShoppingListState(
    lists: lists ?? this.lists,
    itemsByListId: itemsByListId ?? this.itemsByListId,
    loadedItemListIds: loadedItemListIds ?? this.loadedItemListIds,
    hasLoadedLists: hasLoadedLists ?? this.hasLoadedLists,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : (error ?? this.error),
  );
}

class ShoppingListNotifier extends Notifier<ShoppingListState> {
  int _listsRequestId = 0;
  final Map<int, int> _itemsRequestIdByListId = {};
  final Map<int, int> _pendingOpsByListId = {};

  @override
  ShoppingListState build() {
    final unsubscribe = ref.read(dataChangeBusProvider).subscribe((event) async {
      if (!ref.mounted) return;
      switch (event) {
        case WalletDeletedEvent():
          await refreshLists();
        case TransactionsDeletedEvent(
          :final transactionIds,
          :final isRestore,
        ):
          if (isRestore ||
              !state.hasLoadedLists ||
              state.lists.any(
                (l) => transactionIds.contains(l.linkedTransactionId),
              )) {
            await refreshLists();
          }
        case LoanPaymentMutatedEvent(:final transactionChanged):
          if (transactionChanged) {
            await refreshLists();
          }
        case CategoryUpdatedEvent():
        case RecurringTransactionsCreatedEvent():
          break;
      }
    });
    ref.onDispose(unsubscribe);
    return const ShoppingListState();
  }

  Future<void> refreshLists() async {
    if (!ref.mounted) return;
    final reqId = ++_listsRequestId;
    state = state.copyWith(isLoading: !state.hasLoadedLists, clearError: true);
    try {
      final lists = await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .selectAll();
      if (!ref.mounted || reqId != _listsRequestId) return;
      state = state.copyWith(
        lists: lists,
        hasLoadedLists: true,
        isLoading: false,
      );
    } catch (e) {
      if (!ref.mounted || reqId != _listsRequestId) return;
      state = state.copyWith(
        hasLoadedLists: true,
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadItems(int listId) async {
    final reqId = (_itemsRequestIdByListId[listId] ?? 0) + 1;
    _itemsRequestIdByListId[listId] = reqId;
    try {
      final items = await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .selectItems(listId);
      if (!ref.mounted || _itemsRequestIdByListId[listId] != reqId) return;
      final nextMap = Map<int, List<ShoppingListItem>>.from(
        state.itemsByListId,
      );
      nextMap[listId] = items;
      final nextLoaded = Set<int>.from(state.loadedItemListIds)..add(listId);
      state = state.copyWith(
        itemsByListId: nextMap,
        loadedItemListIds: nextLoaded,
        clearError: true,
      );
    } catch (e) {
      if (!ref.mounted || _itemsRequestIdByListId[listId] != reqId) return;
      state = state.copyWith(error: e.toString());
    }
  }

  List<ShoppingListItem> _sortItems(List<ShoppingListItem> items) {
    final copy = List<ShoppingListItem>.from(items);
    copy.sort((a, b) {
      if (a.isChecked != b.isChecked) return a.isChecked ? 1 : -1;
      final sortCmp = a.sort.compareTo(b.sort);
      return sortCmp != 0 ? sortCmp : a.id.compareTo(b.id);
    });
    return copy;
  }

  void _applyOptimisticItems(int listId, List<ShoppingListItem> updatedItems) {
    final sorted = _sortItems(updatedItems);
    final nextMap = Map<int, List<ShoppingListItem>>.from(state.itemsByListId);
    nextMap[listId] = sorted;

    final checkedCount = sorted.where((i) => i.isChecked).length;
    final checkedAmount = sorted
        .where((i) => i.isChecked)
        .fold<double>(0, (sum, i) => sum + i.lineTotal);
    final totalAmount = sorted.fold<double>(0, (sum, i) => sum + i.lineTotal);

    final updatedLists = [
      for (final l in state.lists)
        if (l.id == listId)
          l.copyWith(
            totalCount: sorted.length,
            checkedCount: checkedCount,
            totalAmount: totalAmount,
            checkedAmount: checkedAmount,
          )
        else
          l,
    ];

    state = state.copyWith(
      itemsByListId: nextMap,
      lists: updatedLists,
      clearError: true,
    );
  }

  Future<int?> createList({
    required String title,
    int style = 0,
    int tint = 0,
    List<ShoppingListItem> items = const [],
    int? walletId,
    double? budgetLimit,
  }) async {
    final now = DateTime.now();
    final draft = ShoppingList(
      title: title.trim(),
      style: style,
      tint: tint,
      walletId: walletId,
      budgetLimit: (budgetLimit != null && budgetLimit > 0)
          ? budgetLimit
          : null,
      createdAt: now,
      updatedAt: now,
    );
    try {
      final table = ref.read(sqlProviderProvider).shoppingLists;
      final id = items.isEmpty
          ? await table.insertList(draft)
          : await table.restoreList(draft, items);
      await refreshLists();
      return id;
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<int?> duplicateList(
    int sourceListId, {
    required String newTitle,
  }) async {
    try {
      final id = await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .duplicateList(sourceListId, newTitle: newTitle);
      await refreshLists();
      return id;
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<void> updateList(ShoppingList list) async {
    try {
      await ref.read(sqlProviderProvider).shoppingLists.updateList(list);
      await refreshLists();
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> setArchived(int id, bool archived) async {
    try {
      await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .setArchived(id, archived);
      await refreshLists();
      return true;
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
      return false;
    }
  }

  /// Deletes the list and returns it with its items (for Undo), or null on
  /// failure.
  Future<(ShoppingList, List<ShoppingListItem>)?> deleteList(int id) async {
    try {
      final sql = ref.read(sqlProviderProvider).shoppingLists;
      final list = await sql.selectById(id);
      if (list == null) return null;
      final items = await sql.selectItems(id);
      await sql.deleteList(id);
      if (!ref.mounted) return (list, items);
      final nextMap = Map<int, List<ShoppingListItem>>.from(
        state.itemsByListId,
      );
      nextMap.remove(id);
      final nextLoaded = Set<int>.from(state.loadedItemListIds)..remove(id);
      state = state.copyWith(
        itemsByListId: nextMap,
        loadedItemListIds: nextLoaded,
      );
      await refreshLists();
      return (list, items);
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
      return null;
    }
  }

  /// UI undo keeps IDs so a second pending undo still targets the same list.
  Future<void> undoDeletion(
    int listId,
    List<ShoppingListItem> items, {
    ShoppingList? list,
  }) async {
    final db = ref.read(sqlProviderProvider).database;
    await db.transaction((tx) async {
      if (list != null) {
        final data = list.toMap();
        for (final (field, table) in [
          ('wallet_id', 'wallets'),
          ('linked_transaction_id', 'transactions'),
        ]) {
          if (data[field] != null &&
              (await tx.query(
                table,
                columns: ['_id'],
                where: '_id=?',
                whereArgs: [data[field]],
              )).isEmpty) {
            data[field] = null;
          }
        }
        await tx.insert('shopping_lists', data);
      }
      final batch = tx.batch();
      for (final item in items) {
        batch.insert('shopping_list_items', item.toMap());
      }
      await batch.commit(noResult: true);
    });
    if (ref.mounted) await Future.wait([refreshLists(), loadItems(listId)]);
  }

  /// Restores a deleted list with its items under a new id (Undo).
  Future<int?> restoreList(
    ShoppingList list,
    List<ShoppingListItem> items,
  ) async {
    try {
      final sql = ref.read(sqlProviderProvider);
      var restored = list;
      final linkedId = list.linkedTransactionId;
      if (linkedId != null &&
          await sql.transactions.selectById(linkedId) == null) {
        restored = list.copyWith(clearLinkedTransactionId: true);
      }
      final newId = await sql.shoppingLists.restoreList(restored, items);
      await refreshLists();
      return newId;
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<bool> addItem({
    required int listId,
    required String name,
    double? price,
    double quantity = 1.0,
    ShoppingItemUnit? unit,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;

    final item = ShoppingListItem(
      listId: listId,
      name: trimmed,
      price: (price != null && price > 0) ? price : null,
      quantity: quantity > 0 ? quantity : 1.0,
      sort: 0,
      unit: unit,
    );
    try {
      await ref.read(sqlProviderProvider).shoppingLists.insertItem(item);
      await Future.wait([loadItems(listId), refreshLists()]);
      return true;
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> updateItem(ShoppingListItem item) async {
    final normalized = item.copyWith(
      name: item.name.trim(),
      price: (item.price != null && item.price! > 0) ? item.price : null,
      clearPrice: item.price == null || item.price! <= 0,
      quantity: item.quantity > 0 ? item.quantity : 1.0,
    );
    try {
      await ref.read(sqlProviderProvider).shoppingLists.updateItem(normalized);
      await Future.wait([loadItems(normalized.listId), refreshLists()]);
      return true;
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<void> toggleItem(ShoppingListItem item) async {
    final listId = item.listId;
    final nextChecked = !item.isChecked;
    _pendingOpsByListId[listId] = (_pendingOpsByListId[listId] ?? 0) + 1;

    final currentItems = state.itemsByListId[listId];
    if (currentItems != null) {
      final updatedItems = [
        for (final i in currentItems)
          if (i.id == item.id) i.copyWith(isChecked: nextChecked) else i,
      ];
      _applyOptimisticItems(listId, updatedItems);
    }

    var failed = false;
    try {
      await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .toggleItemChecked(item.id, listId, nextChecked);
    } catch (e) {
      failed = true;
      if (ref.mounted) {
        state = state.copyWith(error: e.toString());
      }
    } finally {
      final remaining = (_pendingOpsByListId[listId] ?? 1) - 1;
      if (remaining <= 0) {
        _pendingOpsByListId.remove(listId);
        if (ref.mounted) {
          if (failed) {
            await Future.wait([loadItems(listId), refreshLists()]);
          } else {
            await refreshLists();
          }
        }
      } else {
        _pendingOpsByListId[listId] = remaining;
      }
    }
  }

  Future<bool> deleteItem(ShoppingListItem item) async {
    final listId = item.listId;
    _pendingOpsByListId[listId] = (_pendingOpsByListId[listId] ?? 0) + 1;

    final currentItems = state.itemsByListId[listId];
    if (currentItems != null) {
      final remaining = currentItems.where((i) => i.id != item.id).toList();
      _applyOptimisticItems(listId, remaining);
    }

    var failed = false;
    try {
      await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .deleteItem(item.id, listId);
    } catch (e) {
      failed = true;
      if (ref.mounted) {
        state = state.copyWith(error: e.toString());
      }
    } finally {
      final remaining = (_pendingOpsByListId[listId] ?? 1) - 1;
      if (remaining <= 0) {
        _pendingOpsByListId.remove(listId);
        if (ref.mounted) {
          if (failed) {
            await Future.wait([loadItems(listId), refreshLists()]);
          } else {
            await refreshLists();
          }
        }
      } else {
        _pendingOpsByListId[listId] = remaining;
      }
    }
    return !failed;
  }

  Future<bool> restoreItem(ShoppingListItem item) async {
    try {
      await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .insertItem(item.copyWith(id: 0));
      await Future.wait([loadItems(item.listId), refreshLists()]);
      return true;
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<void> setAllItemsChecked(int listId, bool isChecked) async {
    final currentItems = state.itemsByListId[listId];
    if (currentItems != null) {
      _applyOptimisticItems(listId, [
        for (final i in currentItems) i.copyWith(isChecked: isChecked),
      ]);
    }
    try {
      await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .setAllItemsChecked(listId, isChecked);
      await Future.wait([loadItems(listId), refreshLists()]);
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(error: e.toString());
        await Future.wait([loadItems(listId), refreshLists()]);
      }
    }
  }

  /// Deletes checked items and returns them (for Undo).
  Future<List<ShoppingListItem>> deleteCheckedItems(int listId) async {
    final currentItems = state.itemsByListId[listId];
    if (currentItems != null) {
      _applyOptimisticItems(
        listId,
        currentItems.where((i) => !i.isChecked).toList(),
      );
    }
    try {
      final deleted = await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .deleteCheckedItems(listId);
      await Future.wait([loadItems(listId), refreshLists()]);
      return deleted;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(error: e.toString());
        await Future.wait([loadItems(listId), refreshLists()]);
      }
      return const [];
    }
  }

  /// Re-inserts previously deleted items preserving their state (Undo).
  Future<bool> restoreItems(List<ShoppingListItem> items) =>
      applyBatch([for (final item in items) item.copyWith(id: 0)]);

  Future<bool> applyBatch(List<ShoppingListItem> items) async {
    if (items.isEmpty) return true;
    final listId = items.first.listId;
    try {
      await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .insertItemsBatch(items, updateExisting: true);
      await Future.wait([loadItems(listId), refreshLists()]);
      return true;
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
      return false;
    }
  }

  /// Persists a new order of the unchecked items (drag-to-reorder).
  Future<void> reorderItems(int listId, List<int> orderedItemIds) async {
    final currentItems = state.itemsByListId[listId];
    if (currentItems != null) {
      final byId = {for (final i in currentItems) i.id: i};
      final reordered = <ShoppingListItem>[
        for (var i = 0; i < orderedItemIds.length; i++)
          if (byId[orderedItemIds[i]] != null)
            byId[orderedItemIds[i]]!.copyWith(sort: i + 1),
        ...currentItems.where((i) => i.isChecked),
      ];
      _applyOptimisticItems(listId, reordered);
    }
    try {
      await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .reorderItems(listId, orderedItemIds);
      await refreshLists();
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(error: e.toString());
        await loadItems(listId);
      }
    }
  }

  Future<void> linkTransaction(int listId, int? transactionId) async {
    try {
      await ref
          .read(sqlProviderProvider)
          .shoppingLists
          .setLinkedTransaction(listId, transactionId);
      await refreshLists();
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> finish(
    ShoppingList list, {
    required bool archive,
    required bool move,
    void Function(Future<void> Function())? registerUndo,
  }) async {
    try {
      final table = ref.read(sqlProviderProvider).shoppingLists;
      final transfer = await table.finish(list, archive: archive, move: move);
      await Future.wait([loadItems(list.id), refreshLists()]);
      if (archive || move) {
        registerUndo?.call(() async {
          await table.undoFinish(list, transfer);
          if (!ref.mounted) return;
          await Future.wait([
            loadItems(list.id),
            refreshLists(),
            if (transfer != null) loadItems(transfer.id),
          ]);
        });
      }
      return true;
    } catch (e) {
      if (ref.mounted) state = state.copyWith(error: e.toString());
      return false;
    }
  }

  void clearError() => state = state.copyWith(clearError: true);
}

final shoppingListNotifierProvider =
    NotifierProvider<ShoppingListNotifier, ShoppingListState>(
      ShoppingListNotifier.new,
    );
