import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Domain events broadcast when a SQLite mutation affects state owned by
/// other Riverpod notifiers.
sealed class DataChangeEvent {
  const DataChangeEvent();
}

final class WalletDeletedEvent extends DataChangeEvent {
  const WalletDeletedEvent({
    required this.walletId,
    required this.affectedLoanIds,
    required this.isRestore,
  });

  final int walletId;
  final Set<int> affectedLoanIds;
  final bool isRestore;
}

final class TransactionsDeletedEvent extends DataChangeEvent {
  const TransactionsDeletedEvent({
    required this.transactionIds,
    required this.affectedLoanIds,
    required this.isRestore,
  });

  final Set<int> transactionIds;
  final Set<int> affectedLoanIds;
  final bool isRestore;
}

final class LoanPaymentMutatedEvent extends DataChangeEvent {
  const LoanPaymentMutatedEvent({
    required this.loanId,
    this.walletId,
    required this.transactionChanged,
    required this.isRestore,
  });

  final int loanId;
  final int? walletId;
  final bool transactionChanged;
  final bool isRestore;
}

final class CategoryUpdatedEvent extends DataChangeEvent {
  const CategoryUpdatedEvent({required this.categoryId});

  final int categoryId;
}

final class RecurringTransactionsCreatedEvent extends DataChangeEvent {
  const RecurringTransactionsCreatedEvent();
}

typedef DataChangeHandler = Future<void> Function(DataChangeEvent event);

/// Awaitable in-memory event bus scoped to a Riverpod [ProviderContainer].
///
/// Notifiers emit domain events after committing SQLite mutations and
/// subscribe in `build()` (unsubscribing via `ref.onDispose`) so they never
/// need to import each other or issue direct cascading `refresh*()` calls.
class DataChangeBus {
  final Set<DataChangeHandler> _handlers = <DataChangeHandler>{};

  void Function() subscribe(DataChangeHandler handler) {
    _handlers.add(handler);
    return () => _handlers.remove(handler);
  }

  Future<void> emit(DataChangeEvent event) async {
    final snapshot = List<DataChangeHandler>.of(_handlers);
    for (final handler in snapshot) {
      if (_handlers.contains(handler)) {
        await handler(event);
      }
    }
  }
}

final dataChangeBusProvider = Provider<DataChangeBus>((ref) => DataChangeBus());
