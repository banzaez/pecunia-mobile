import 'package:pecunia/data/sql/sql_undo.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/loan_notifier.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/shopping_list_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';

part 'wallet_notifier.g.dart';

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

@Riverpod(keepAlive: true, name: 'walletNotifierProvider')
class WalletNotifier extends _$WalletNotifier {
  var _isDeleting = false;

  @override
  WalletState build() {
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
        await sql.reloadUserData();
        if (!ref.mounted) return;
        ref.invalidate(recurringNotifierProvider);
        await refreshWallets();
        await ref.read(shoppingListNotifierProvider.notifier).refreshLists();
        final loans = ref.read(loanNotifierProvider.notifier);
        await loans.refreshLoans();
        for (final loanId in deleted.paymentLoans) {
          await loans.loadPayments(loanId);
        }
        ref.read(transactionNotifierProvider.notifier).notifyExternalMutation();
      });
      await sql.reloadUserData();
      if (!ref.mounted) return;
      ref.invalidate(recurringNotifierProvider);
      ref.read(transactionNotifierProvider.notifier).notifyExternalMutation();
      await ref.read(shoppingListNotifierProvider.notifier).refreshLists();
      await ref.read(loanNotifierProvider.notifier).refreshLoans();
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
