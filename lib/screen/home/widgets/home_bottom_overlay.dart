import 'dart:ui';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/home/home_bottom_layout.dart';
import 'package:pecunia/screen/home/widgets/wallet_dots.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/setting_transaction/setting_transaction.dart';
import 'package:pecunia/widgets/transfer/transfer_sheet.dart';

class HomeBottomOverlay extends ConsumerWidget {
  const HomeBottomOverlay({super.key});

  static const _barRadius = 26.0;
  static const _fabSize = 56.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    final currentWalletId = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.id),
    );
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    final currentIndex = wallets.indexWhere((e) => e.id == currentWalletId);
    final hasMultipleWallets = wallets.length > 1;

    final accent = AppColors.brandAccent(context);
    final barBg = isDark
        ? AppColors.darkSurface.withValues(alpha: 0.92)
        : AppColors.lightSurface.withValues(alpha: 0.95);
    final borderColor = AppColors.cardBorder(context);

    void stepWallet(int direction) {
      AppHaptics.selection();
      ref.read(homeNotifierProvider.notifier).stepWallet(direction);
    }

    void showQuickAddMenu() {
      AppHaptics.medium();
      appBottomSheet(
        context,
        _QuickAddMenuSheet(
          hasMultipleWallets: hasMultipleWallets,
          onExpense: () {
            Navigator.of(context).pop();
            SettingTransaction.setting(context, TransactionType.expense);
          },
          onIncome: () {
            Navigator.of(context).pop();
            SettingTransaction.setting(context, TransactionType.income);
          },
          onTransfer: () {
            Navigator.of(context).pop();
            appBottomSheet(context, const TransferSheet());
          },
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        HomeBottomLayout.bottomInset(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasMultipleWallets) ...[
            WalletDots(
              walletCount: wallets.length,
              currentIndex: currentIndex,
              onStep: stepWallet,
            ),
            const SizedBox(height: 6),
          ],
          SizedBox(
            height: 76,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                // Pill navigation bar
                Container(
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_barRadius),
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.45 : 0.08,
                        ),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_barRadius),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: ColoredBox(
                        color: barBg,
                        child: Row(
                          children: [
                            Expanded(
                              child: _NavItem(
                                icon: Icons.home_rounded,
                                label: l10n.navHome,
                                isActive: true,
                                accent: accent,
                                onTap: () {},
                              ),
                            ),
                            Expanded(
                              child: _NavItem(
                                icon: Icons.bar_chart_rounded,
                                label: l10n.analyticsTitle,
                                isActive: false,
                                accent: accent,
                                onTap: () =>
                                    context.push(AppRoute.analytics.path),
                              ),
                            ),
                            const SizedBox(width: _fabSize + 12),
                            Expanded(
                              child: _NavItem(
                                icon: Icons.grid_view_rounded,
                                label: l10n.categoriesTitle,
                                isActive: false,
                                accent: accent,
                                onTap: () =>
                                    context.push(AppRoute.categories.path),
                              ),
                            ),
                            Expanded(
                              child: _NavItem(
                                icon: Icons.settings_outlined,
                                label: l10n.profileTitle,
                                isActive: false,
                                accent: accent,
                                onTap: () =>
                                    context.push(AppRoute.profile.path),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Elevated glowing green + FAB
                Positioned(
                  top: 0,
                  child: _AddFab(
                    size: _fabSize,
                    accent: accent,
                    isDark: isDark,
                    tooltip: l10n.settingTranTitleNew,
                    onTap: () {
                      AppHaptics.medium();
                      SettingTransaction.setting(
                        context,
                        TransactionType.expense,
                      );
                    },
                    onLongPress: showQuickAddMenu,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? accent : AppColors.neutralSecondary(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.text10w600(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddFab extends StatelessWidget {
  const _AddFab({
    required this.size,
    required this.accent,
    required this.isDark,
    required this.tooltip,
    required this.onTap,
    required this.onLongPress,
  });

  final double size;
  final Color accent;
  final bool isDark;
  final String tooltip;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF34D399), Color(0xFF22C55E)]
                : const [Color(0xFF22C55E), Color(0xFF16A34A)],
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: isDark ? 0.45 : 0.35),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Center(
              child: Icon(
                Icons.add_rounded,
                size: 30,
                color: isDark ? const Color(0xFF052E16) : Colors.white,
              ),
            ),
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
  });

  final bool hasMultipleWallets;
  final VoidCallback onExpense;
  final VoidCallback onIncome;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _QuickAddTile(
            icon: Icons.arrow_upward_rounded,
            color: AppColors.incomeOnSurface(context),
            title: l10n.homeButtonIncome,
            isDark: isDark,
            onTap: onIncome,
          ),
          const SizedBox(height: 10),
          _QuickAddTile(
            icon: Icons.arrow_downward_rounded,
            color: AppColors.expenseAccent(context),
            title: l10n.homeButtonExpense,
            isDark: isDark,
            onTap: onExpense,
          ),
          if (hasMultipleWallets) ...[
            const SizedBox(height: 10),
            _QuickAddTile(
              icon: Icons.swap_horiz_rounded,
              color: AppColors.brandAccent(context),
              title: l10n.transferTitle,
              isDark: isDark,
              onTap: onTransfer,
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickAddTile extends StatelessWidget {
  const _QuickAddTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceElevated(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder(context)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.18 : 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyle.text16w600(),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.neutralMuted(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
