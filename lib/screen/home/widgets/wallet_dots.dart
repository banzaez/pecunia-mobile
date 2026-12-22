import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';

class WalletDots extends StatelessWidget {
  const WalletDots({
    super.key,
    required this.walletCount,
    required this.currentIndex,
    required this.onStep,
  });

  final int walletCount;
  final int currentIndex;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    if (walletCount <= 1) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = AppColors.onSurfaceVariant(context);
    final primary = AppColors.primary(context);
    final outlineVariant = AppColors.outlineVariant(context);
    final capsuleColor = AppColors.surfaceContainerLowest(context)
        .withValues(alpha: 0.90);
    final localizations = MaterialLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: capsuleColor,
        borderRadius: AppRadius.fullAll,
        border: Border.all(color: outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _chevron(
            icon: Icons.chevron_left_rounded,
            tooltip: localizations.previousPageTooltip,
            color: muted,
            enabled: currentIndex > 0,
            onTap: () => onStep(-1),
          ),
          const SizedBox(width: 4),
          Semantics(
            label: '${currentIndex + 1} / $walletCount',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity.abs() < 120) return;
                onStep(-velocity.sign.toInt());
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(walletCount, (index) {
                  final isActive = currentIndex == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    width: isActive ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.fullAll,
                      color: isActive ? primary : outlineVariant,
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(width: 4),
          _chevron(
            icon: Icons.chevron_right_rounded,
            tooltip: localizations.nextPageTooltip,
            color: muted,
            enabled: currentIndex < walletCount - 1,
            onTap: () => onStep(1),
          ),
        ],
      ),
      ),
    );
  }

  Widget _chevron({
    required IconData icon,
    required String tooltip,
    required Color color,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: AppRadius.fullAll,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Icon(
              icon,
              size: 16,
              color: enabled ? color : color.withValues(alpha: 0.3),
            ),
          ),
        ),
      ),
    );
  }
}
