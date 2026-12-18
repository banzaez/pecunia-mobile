import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/screen/analytics/analytics_screen.dart';
import 'package:pecunia/screen/backup/backup_screen.dart';
import 'package:pecunia/screen/categories/categories_screen.dart';
import 'package:pecunia/screen/currency_rates/currency_rates_screen.dart';
import 'package:pecunia/screen/lists/shopping_list_detail_screen.dart';
import 'package:pecunia/screen/loans/loan_detail_screen.dart';
import 'package:pecunia/screen/loans/loan_form_screen.dart';
import 'package:pecunia/screen/main_shell/main_shell_screen.dart';
import 'package:pecunia/screen/recurring/recurring_form_screen.dart';
import 'package:pecunia/screen/recurring/recurring_screen.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_screen.dart';
import 'package:pecunia/screen/transactions/transactions_arguments.dart';
import 'package:pecunia/screen/transactions/transactions_screen.dart';
import 'package:pecunia/screen/transfer/transfer_arguments.dart';
import 'package:pecunia/screen/transfer/transfer_screen.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_arguments.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_screen.dart';
import 'package:pecunia/screen/wallets/wallets_screen.dart';
import 'package:pecunia/screen/profile/donate_screen.dart';
import 'package:pecunia/widgets/route_error_screen.dart';

enum AppRoute {
  home,
  lists,
  shoppingListDetail,
  loans,
  loanDetail,
  loanForm,
  analytics,
  backup,
  categories,
  currencyRates,
  profile,
  recurring,
  recurringForm,
  transactions,
  transactionForm,
  transfer,
  wallets,
  walletForm,
  donate;

  String get path => switch (this) {
    home => '/',
    lists => '/lists',
    shoppingListDetail => '/lists/:id',
    loans => '/loans',
    loanDetail => '/loans/:id',
    loanForm => '/loan-form',
    analytics => '/analytics',
    backup => '/backup',
    categories => '/categories',
    currencyRates => '/currency-rates',
    profile => '/profile',
    recurring => '/recurring',
    recurringForm => '/recurring-form',
    transactions => '/transactions',
    transactionForm => '/transaction-form',
    transfer => '/transfer',
    wallets => '/wallets',
    walletForm => '/wallet-form',
    donate => '/donate',
  };

  String get name => switch (this) {
    home => 'home',
    lists => 'lists',
    shoppingListDetail => 'shoppingListDetail',
    loans => 'loans',
    loanDetail => 'loanDetail',
    loanForm => 'loanForm',
    analytics => 'analytics',
    backup => 'backup',
    categories => 'categories',
    currencyRates => 'currencyRates',
    profile => 'profile',
    recurring => 'recurring',
    recurringForm => 'recurringForm',
    transactions => 'transactions',
    transactionForm => 'transactionForm',
    transfer => 'transfer',
    wallets => 'wallets',
    walletForm => 'walletForm',
    donate => 'donate',
  };
}

final appRouter = GoRouter(
  initialLocation: AppRoute.home.path,
  errorBuilder: (context, state) => RouteErrorScreen(error: state.error),
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          MainShellScreen(location: state.uri.path),
      routes: [
        GoRoute(
          path: AppRoute.home.path,
          name: AppRoute.home.name,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: SizedBox.shrink()),
        ),
        GoRoute(
          path: AppRoute.lists.path,
          name: AppRoute.lists.name,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: SizedBox.shrink()),
        ),
        GoRoute(
          path: AppRoute.loans.path,
          name: AppRoute.loans.name,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: SizedBox.shrink()),
        ),
        GoRoute(
          path: AppRoute.profile.path,
          name: AppRoute.profile.name,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: SizedBox.shrink()),
        ),
      ],
    ),
    GoRoute(
      path: AppRoute.shoppingListDetail.path,
      name: AppRoute.shoppingListDetail.name,
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        if (id == null || id <= 0) {
          return const RouteErrorScreen();
        }
        return ShoppingListDetailScreen(
          listId: id,
          focusInput: state.uri.queryParameters['new'] == '1',
        );
      },
    ),
    GoRoute(
      path: AppRoute.loanDetail.path,
      name: AppRoute.loanDetail.name,
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        if (id == null || id <= 0) {
          return const RouteErrorScreen();
        }
        return LoanDetailScreen(
          loanId: id,
          showHistory: state.uri.queryParameters["tab"] == "history",
        );
      },
    ),
    GoRoute(
      path: AppRoute.loanForm.path,
      name: AppRoute.loanForm.name,
      pageBuilder: (context, state) {
        final extra = state.extra;
        return CustomTransitionPage<bool>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 220),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          child: LoanFormScreen(existing: extra is Loan ? extra : null),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.12),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
      },
    ),
    GoRoute(
      path: AppRoute.analytics.path,
      name: AppRoute.analytics.name,
      builder: (context, state) => const AnalyticsScreen(),
    ),
    GoRoute(
      path: AppRoute.backup.path,
      name: AppRoute.backup.name,
      builder: (context, state) => const BackupScreen(),
    ),
    GoRoute(
      path: AppRoute.categories.path,
      name: AppRoute.categories.name,
      builder: (context, state) => const CategoriesScreen(),
    ),
    GoRoute(
      path: AppRoute.currencyRates.path,
      name: AppRoute.currencyRates.name,
      builder: (context, state) => const CurrencyRatesScreen(),
    ),
    GoRoute(
      path: AppRoute.recurring.path,
      name: AppRoute.recurring.name,
      builder: (context, state) => const RecurringScreen(),
    ),
    GoRoute(
      path: AppRoute.recurringForm.path,
      name: AppRoute.recurringForm.name,
      pageBuilder: (context, state) {
        final extra = state.extra;
        return CustomTransitionPage<bool>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 220),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          child: RecurringFormScreen(
            existing: extra is RecurringRule ? extra : null,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.12),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
      },
    ),
    GoRoute(
      path: AppRoute.transactions.path,
      name: AppRoute.transactions.name,
      builder: (context, state) {
        final args = state.extra;
        if (args is! TransactionsArguments) {
          return const RouteErrorScreen();
        }
        return TransactionsScreen(args: args);
      },
    ),
    GoRoute(
      path: AppRoute.transactionForm.path,
      name: AppRoute.transactionForm.name,
      pageBuilder: (context, state) {
        final args = state.extra;
        final child = args is TransactionFormArguments
            ? TransactionFormScreen(args: args)
            : const RouteErrorScreen();
        return CustomTransitionPage<bool>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 220),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          child: child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.12),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
      },
    ),
    GoRoute(
      path: AppRoute.wallets.path,
      name: AppRoute.wallets.name,
      builder: (context, state) => const WalletsScreen(),
    ),
    GoRoute(
      path: AppRoute.walletForm.path,
      name: AppRoute.walletForm.name,
      pageBuilder: (context, state) {
        final args = state.extra;
        return CustomTransitionPage<bool>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 220),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          child: WalletFormScreen(
            args: args is WalletFormArguments
                ? args
                : const WalletFormArguments(),
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.12),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
      },
    ),
    GoRoute(
      path: AppRoute.donate.path,
      name: AppRoute.donate.name,
      builder: (context, state) => const DonateScreen(),
    ),
    GoRoute(
      path: AppRoute.transfer.path,
      name: AppRoute.transfer.name,
      pageBuilder: (context, state) {
        final extra = state.extra;
        return CustomTransitionPage<bool>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 220),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          child: TransferScreen(
            args: extra is TransferArguments ? extra : null,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.12),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
      },
    ),
  ],
);
