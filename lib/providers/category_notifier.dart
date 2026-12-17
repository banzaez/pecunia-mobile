import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'category_notifier.g.dart';

class CategoryState {
  const CategoryState({
    this.customCategories = const [],
    this.hiddenBuiltInIds = const {},
    this.isLoading = false,
    this.error,
  });

  final List<FinanceCategory> customCategories;
  final Set<int> hiddenBuiltInIds;
  final bool isLoading;
  final String? error;

  CategoryState copyWith({
    List<FinanceCategory>? customCategories,
    Set<int>? hiddenBuiltInIds,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) => CategoryState(
    customCategories: customCategories ?? this.customCategories,
    hiddenBuiltInIds: hiddenBuiltInIds ?? this.hiddenBuiltInIds,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : (error ?? this.error),
  );

  bool isHidden(int builtInId) => hiddenBuiltInIds.contains(builtInId);

  List<FinanceCategory> customSubcategoriesOf(
    int parentId, {
    bool includeArchived = false,
  }) => customCategories
      .where(
        (c) => c.parentId == parentId && (includeArchived || !c.isArchived),
      )
      .toList();

  FinanceCategory withMergedSubcategories(
    FinanceCategory category, {
    bool includeArchivedSubcategories = false,
  }) {
    final customSubs = customSubcategoriesOf(
      category.id,
      includeArchived: includeArchivedSubcategories,
    );
    if (customSubs.isEmpty) return category;
    return category.copyWith(
      subcategories: [...category.subcategories, ...customSubs],
    );
  }

  /// Активные категории для выбора в форме транзакции:
  /// видимые встроенные + активные кастомные (с подмешанными кастомными подкатегориями).
  List<FinanceCategory> activeCategories(TransactionType type) {
    final builtIns = type == TransactionType.income
        ? FinanceCategories.incomeCategories
        : FinanceCategories.expenseCategories;
    final otherId = type == TransactionType.income
        ? FinanceCategories.otherIncome.id
        : FinanceCategories.otherExpenses.id;

    final visibleBuiltIns = <FinanceCategory>[];
    FinanceCategory? otherCategory;

    for (final cat in builtIns) {
      if (hiddenBuiltInIds.contains(cat.id)) continue;
      final merged = withMergedSubcategories(cat);
      if (cat.id == otherId) {
        otherCategory = merged;
      } else {
        visibleBuiltIns.add(merged);
      }
    }

    final activeCustomRoots = customRootCategories(
      type,
      includeArchived: false,
    );

    return [...visibleBuiltIns, ...activeCustomRoots, ?otherCategory];
  }

  List<FinanceCategory> builtInCategories(
    TransactionType type, {
    bool includeArchivedSubcategories = true,
  }) {
    final builtIns = type == TransactionType.income
        ? FinanceCategories.incomeCategories
        : FinanceCategories.expenseCategories;
    return builtIns
        .map(
          (cat) => withMergedSubcategories(
            cat,
            includeArchivedSubcategories: includeArchivedSubcategories,
          ),
        )
        .toList();
  }

  List<FinanceCategory> customRootCategories(
    TransactionType type, {
    bool includeArchived = false,
  }) => customCategories
      .where(
        (c) =>
            c.parentId == null &&
            c.type == type &&
            (includeArchived || !c.isArchived),
      )
      .map(
        (cat) => withMergedSubcategories(
          cat,
          includeArchivedSubcategories: includeArchived,
        ),
      )
      .toList();

  FinanceCategory? findById(int id) =>
      FinanceCategories.getCategoryById(id) ??
      customCategories.where((c) => c.id == id).firstOrNull;

  FinanceCategory? resolveCategory(FinanceCategory? category) {
    if (category == null) return null;
    final fresh = findById(category.id) ?? category;
    return withMergedSubcategories(fresh);
  }
}

@Riverpod(keepAlive: true, name: 'categoryNotifierProvider')
class CategoryNotifier extends _$CategoryNotifier {
  @override
  CategoryState build() => CategoryState(
    customCategories: FinanceCategories.customCategories,
    hiddenBuiltInIds: FinanceCategories.hiddenBuiltInIds,
  );

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final db = ref.read(sqlProviderProvider);
      final custom = await db.categories.selectAll(includeArchived: true);
      final hiddenIds = await db.categories.selectHiddenIds();
      if (!ref.mounted) return;
      FinanceCategories.setCustomCategories(custom);
      FinanceCategories.setHiddenBuiltInIds(hiddenIds);
      state = state.copyWith(
        customCategories: custom,
        hiddenBuiltInIds: hiddenIds,
        isLoading: false,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<FinanceCategory?> createCategory({
    required String name,
    required TransactionType type,
    required String iconKey,
    int? parentId,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;

    state = state.copyWith(clearError: true);
    try {
      final db = ref.read(sqlProviderProvider);
      final created = await db.categories.insert(
        name: trimmed,
        type: type,
        iconKey: iconKey,
        parentId: parentId,
      );
      if (!ref.mounted) return created;
      final updated = [...state.customCategories, created];
      FinanceCategories.setCustomCategories(updated);
      state = state.copyWith(customCategories: updated);
      return created;
    } catch (e) {
      if (!ref.mounted) return null;
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<bool> updateCategory({
    required int id,
    required String name,
    required String iconKey,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;

    state = state.copyWith(clearError: true);
    try {
      final db = ref.read(sqlProviderProvider);
      await db.categories.update(id: id, name: trimmed, iconKey: iconKey);
      if (!ref.mounted) return true;
      final updated = state.customCategories
          .map(
            (c) => c.id == id ? c.copyWith(name: trimmed, iconKey: iconKey) : c,
          )
          .toList();
      FinanceCategories.setCustomCategories(updated);
      state = state.copyWith(customCategories: updated);
      await _notifyTransactionsChanged();
      return true;
    } catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> setArchived(int id, {required bool archived}) async {
    state = state.copyWith(clearError: true);
    try {
      final db = ref.read(sqlProviderProvider);
      await db.categories.setArchived(id, archived: archived);
      if (!ref.mounted) return true;
      final updated = state.customCategories.map((c) {
        if (c.id == id) return c.copyWith(isArchived: archived);
        if (archived && c.parentId == id) return c.copyWith(isArchived: true);
        return c;
      }).toList();
      FinanceCategories.setCustomCategories(updated);
      state = state.copyWith(customCategories: updated);
      return true;
    } catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<void> restoreArchiveStatus(
    FinanceCategory original,
    List<FinanceCategory> activeChildren,
  ) async {
    final db = ref.read(sqlProviderProvider).database;
    await db.transaction((tx) async {
      await tx.update(
        'categories',
        {'is_archived': original.isArchived ? 1 : 0},
        where: '_id=?',
        whereArgs: [original.id],
      );
      if (!original.isArchived) {
        for (final child in activeChildren) {
          await tx.update(
            'categories',
            {'is_archived': 0},
            where: '_id=? AND parent_id=?',
            whereArgs: [child.id, original.id],
          );
        }
      }
    });
    if (ref.mounted) await refresh();
  }

  Future<bool> toggleBuiltInVisibility(int builtInId) async {
    if (builtInId == FinanceCategories.transfer.id) return false;

    state = state.copyWith(clearError: true);
    try {
      final db = ref.read(sqlProviderProvider);
      final shouldHide = !state.hiddenBuiltInIds.contains(builtInId);
      await db.categories.setHidden(builtInId, hidden: shouldHide);
      if (!ref.mounted) return true;
      final nextHidden = Set<int>.from(state.hiddenBuiltInIds);
      if (shouldHide) {
        nextHidden.add(builtInId);
      } else {
        nextHidden.remove(builtInId);
      }
      FinanceCategories.setHiddenBuiltInIds(nextHidden);
      state = state.copyWith(hiddenBuiltInIds: nextHidden);
      return true;
    } catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<void> _notifyTransactionsChanged() async {
    final txState = ref.read(transactionNotifierProvider);
    if (txState.walletId > 0) {
      await ref.read(transactionNotifierProvider.notifier).refreshAll();
    }
  }

  void clearError() => state = state.copyWith(clearError: true);
}
