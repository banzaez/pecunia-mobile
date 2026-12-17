import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/shopping_list_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/lists/widgets/shopping_list_form_sheet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/setting_transaction/setting_transaction.dart';

enum FloatingNavTab { home, lists, loans, profile }

class FloatingBottomNav extends ConsumerWidget {
  const FloatingBottomNav({
    super.key,
    required this.activeTab,
    this.topWidget,
    this.onPrimaryAction,
  });

  final FloatingNavTab activeTab;
  final Widget? topWidget;
  final VoidCallback? onPrimaryAction;

  static const double _barRadius = 9999;

  void _navigateToTab(BuildContext context, FloatingNavTab target) {
    if (target == activeTab) return;
    final router = GoRouter.maybeOf(context);
    if (router == null) return;

    final targetPath = switch (target) {
      FloatingNavTab.home => AppRoute.home.path,
      FloatingNavTab.lists => AppRoute.lists.path,
      FloatingNavTab.loans => AppRoute.loans.path,
      FloatingNavTab.profile => AppRoute.profile.path,
    };

    if (target == FloatingNavTab.home) {
      router.go(targetPath);
    } else if (activeTab == FloatingNavTab.home) {
      router.push(targetPath);
    } else {
      router.pushReplacement(targetPath);
    }
  }

  Future<void> _createShoppingList(BuildContext context, WidgetRef ref) async {
    final result = await showShoppingListFormSheet(context);
    if (result == null || !context.mounted) return;
    final id = await ref
        .read(shoppingListNotifierProvider.notifier)
        .createList(
          items: result.items,
          title: result.title,
          style: result.style,
          tint: result.tint,
          walletId: result.walletId,
          budgetLimit: result.budgetLimit,
        );
    if (id != null && context.mounted) {
      await context.push('/lists/$id?new=1');
    }
  }

  void _showQuickAddMenu(BuildContext context, WidgetRef ref) {
    final hasMultipleWallets =
        ref.read(walletNotifierProvider).wallets.length > 1;
    final rootContext = context;
    AppHaptics.medium();
    appBottomSheet(
      context,
      _QuickAddMenuSheet(
        hasMultipleWallets: hasMultipleWallets,
        onExpense: () {
          Navigator.of(rootContext).pop();
          SettingTransaction.setting(rootContext, TransactionType.expense);
        },
        onIncome: () {
          Navigator.of(rootContext).pop();
          SettingTransaction.setting(rootContext, TransactionType.income);
        },
        onTransfer: () {
          Navigator.of(rootContext).pop();
          rootContext.push(AppRoute.transfer.path);
        },
        onNewList: () {
          Navigator.of(rootContext).pop();
          if (onPrimaryAction != null && activeTab == FloatingNavTab.lists) {
            onPrimaryAction!();
          } else {
            _createShoppingList(rootContext, ref);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primary = AppColors.primary(context);
    final onPrimary = AppColors.onPrimary(context);
    final barBg = AppColors.surfaceContainerLowest(context)
        .withValues(alpha: 0.90);
    final borderColor = AppColors.outlineVariant(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        (bottomPadding > 0 ? bottomPadding : 8) + 8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (topWidget != null) ...[topWidget!, const SizedBox(height: 8)],
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_barRadius),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_barRadius),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: ColoredBox(
                  color: barBg,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _NavTabItem(
                            icon: activeTab == FloatingNavTab.home
                                ? Icons.receipt_long_rounded
                                : Icons.receipt_long_outlined,
                            label: l10n.navHome,
                            isActive: activeTab == FloatingNavTab.home,
                            activeColor: primary,
                            onTap: () =>
                                _navigateToTab(context, FloatingNavTab.home),
                          ),
                        ),
                        Expanded(
                          child: _NavTabItem(
                            icon: activeTab == FloatingNavTab.lists
                                ? Icons.shopping_bag_rounded
                                : Icons.shopping_bag_outlined,
                            label: l10n.listsTitle,
                            isActive: activeTab == FloatingNavTab.lists,
                            activeColor: primary,
                            onTap: () =>
                                _navigateToTab(context, FloatingNavTab.lists),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Builder(
                              builder: (context) {
                                final isListsTab =
                                    activeTab == FloatingNavTab.lists;
                                final isLoansTab =
                                    activeTab == FloatingNavTab.loans;
                                return Tooltip(
                                  message: isListsTab
                                      ? l10n.shoppingListCreateTitle
                                      : isLoansTab
                                      ? l10n.loanFormNewTitle
                                      : l10n.settingTranTitleNew,
                                  child: Material(
                                    color: primary,
                                    shape: const CircleBorder(),
                                    elevation: 2,
                                    shadowColor: primary.withValues(
                                      alpha: 0.35,
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Ink(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            AppColors.primaryContainer(context),
                                            primary,
                                          ],
                                        ),
                                      ),
                                      child: InkWell(
                                        onTap: () {
                                          AppHaptics.medium();
                                          if (onPrimaryAction != null) {
                                            onPrimaryAction!();
                                          } else if (isListsTab) {
                                            _createShoppingList(context, ref);
                                          } else {
                                            SettingTransaction.setting(
                                              context,
                                              TransactionType.expense,
                                            );
                                          }
                                        },
                                        onLongPress: () =>
                                            _showQuickAddMenu(context, ref),
                                        child: SizedBox(
                                          width: 48,
                                          height: 48,
                                          child: AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            child: Icon(
                                              isListsTab
                                                  ? Icons.playlist_add_rounded
                                                  : isLoansTab
                                                  ? Icons.add_card_rounded
                                                  : Icons.add_rounded,
                                              key: ValueKey(activeTab),
                                              size: 26,
                                              color: onPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        Expanded(
                          child: _NavTabItem(
                            icon: activeTab == FloatingNavTab.loans
                                ? Icons.credit_card_rounded
                                : Icons.credit_card_outlined,
                            label: l10n.loansTitle,
                            isActive: activeTab == FloatingNavTab.loans,
                            activeColor: primary,
                            onTap: () =>
                                _navigateToTab(context, FloatingNavTab.loans),
                          ),
                        ),
                        Expanded(
                          child: _NavTabItem(
                            icon: activeTab == FloatingNavTab.profile
                                ? Icons.person_rounded
                                : Icons.person_outlined,
                            label: l10n.profileTitle,
                            isActive: activeTab == FloatingNavTab.profile,
                            activeColor: primary,
                            onTap: () =>
                                _navigateToTab(context, FloatingNavTab.profile),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? activeColor : AppColors.onSurfaceVariant(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.xlAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.labelSm(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAddMenuSheet extends StatelessWidget {
  const _QuickAddMenuSheet({
    required this.hasMultipleWallets,
    required this.onExpense,
    required this.onIncome,
    required this.onTransfer,
    required this.onNewList,
  });

  final bool hasMultipleWallets;
  final VoidCallback onExpense;
  final VoidCallback onIncome;
  final VoidCallback onTransfer;
  final VoidCallback onNewList;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QuickAddTile(
            icon: Icons.north_east_rounded,
            iconBg: AppColors.expenseContainerColor(context),
            iconColor: AppColors.onExpenseContainerColor(context),
            title: l10n.homeButtonExpense,
            onTap: onExpense,
          ),
          const SizedBox(height: 8),
          _QuickAddTile(
            icon: Icons.south_west_rounded,
            iconBg: AppColors.incomeContainerColor(context),
            iconColor: AppColors.onIncomeContainerColor(context),
            title: l10n.homeButtonIncome,
            onTap: onIncome,
          ),
          if (hasMultipleWallets) ...[
            const SizedBox(height: 8),
            _QuickAddTile(
              icon: Icons.swap_horiz_rounded,
              iconBg: AppColors.surfaceContainer(context),
              iconColor: AppColors.primary(context),
              title: l10n.transferTitle,
              onTap: onTransfer,
            ),
          ],
          const SizedBox(height: 8),
          _QuickAddTile(
            icon: Icons.playlist_add_rounded,
            iconBg: AppColors.surfaceContainer(context),
            iconColor: AppColors.primary(context),
            title: l10n.shoppingListCreateTitle,
            onTap: onNewList,
          ),
        ],
      ),
    );
  }
}

class _QuickAddTile extends StatelessWidget {
  const _QuickAddTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLow(context),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: AppColors.outlineVariant(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyle.titleMd(
                    color: AppColors.onSurface(context),
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.onSurfaceVariant(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
