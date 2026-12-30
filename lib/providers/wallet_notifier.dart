import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/data/sql/sql_undo.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/data_change_bus.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

const walletErrorLastWallet = '__last_wallet__';

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

class WalletState {
  final List<Wallet> wallets;
  final bool isLoading;
  final String? error;

  const WalletState({
    this.wallets = const [],
    this.isLoading = false,
    this.error,
  });

  WalletState copyWith({
    List<Wallet>? wallets,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) => WalletState(
    wallets: wallets ?? this.wallets,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : (error ?? this.error),
  );
}

// ---------------------------------------------------------------------------
// WalletNotifier
// ---------------------------------------------------------------------------

class WalletNotifier extends Notifier<WalletState> {
  var _isDeleting = false;

  @override
  WalletState build() {
    final unsubscribe = ref.read(dataChangeBusProvider).subscribe((event) async {
      if (!ref.mounted) return;
      if (event is LoanPaymentMutatedEvent && event.transactionChanged) {
        await refreshWallets();
      }
    });
    ref.onDispose(unsubscribe);
    Future.microtask(() {
      if (ref.mounted) refreshWallets();
    });
    return const WalletState();
  }

  // -----------SQL------------------------------------------------------------

  Future<void> refreshWallets() async {
    if (!ref.mounted) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final wallets = await ref.read(sqlProviderProvider).wallets.selectAll();
      if (!ref.mounted) return;
      state = state.copyWith(wallets: wallets, isLoading: false);
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addSQL(Wallet wallet) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await ref.read(sqlProviderProvider).wallets.add(value: wallet);
      await refreshWallets();
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateSQL(Wallet wallet) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await ref.read(sqlProviderProvider).wallets.update(value: wallet);
      await refreshWallets();
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteSQL(int id, {RegisterUndo? registerUndo}) async {
    if (_isDeleting) return;
    if (state.wallets.length <= 1) {
      state = state.copyWith(error: walletErrorLastWallet);
      return;
    }

    _isDeleting = true;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final sql = ref.read(sqlProviderProvider);
      final currentWallets = await sql.wallets.selectAll();
      if (!ref.mounted) return;
      if (currentWallets.length <= 1) {
        state = state.copyWith(
          wallets: currentWallets,
          isLoading: false,
          error: walletErrorLastWallet,
        );
        return;
      }

      final deleted = DeletedRows(sql.database);
      await deleted.deleteWallet(id);
      registerUndo?.call(() async {
        await deleted.restore();
        if (!ref.mounted) return;
        await ref.read(dataChangeBusProvider).emit(
          WalletDeletedEvent(
            walletId: id,
            affectedLoanIds: deleted.paymentLoans,
            isRestore: true,
          ),
        );
        if (!ref.mounted) return;
        await refreshWallets();
      });
      if (!ref.mounted) return;
      await ref.read(dataChangeBusProvider).emit(
        WalletDeletedEvent(
          walletId: id,
          affectedLoanIds: deleted.paymentLoans,
          isRestore: false,
        ),
      );
      if (!ref.mounted) return;
      await refreshWallets();
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    } finally {
      _isDeleting = false;
    }
  }

  void clearError() => state = state.copyWith(clearError: true);
}

final walletNotifierProvider =
    NotifierProvider<WalletNotifier, WalletState>(WalletNotifier.new);
