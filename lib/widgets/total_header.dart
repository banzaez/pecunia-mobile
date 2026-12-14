import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics_total.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_double.dart';

class TotalHeader extends StatelessWidget {
  const TotalHeader({
    super.key,
    required this.total,
    required this.isRoundUp,
    this.showBalance = true,
    this.currencySymbol,
  });

  final AnalyticsTotal total;
  final bool isRoundUp;
  final bool showBalance;
  final String? currencySymbol;

  String _formatAmount(double value, {bool symbolPrefix = true}) {
    final formatted = value.formatSumCustom(roundUp: isRoundUp);
    final sym = currencySymbol;
    if (sym == null || sym.isEmpty) return formatted;
    if (symbolPrefix && (sym == '\$' || sym == '€' || sym == '£')) {
      if (formatted.startsWith('-')) {
        return '-$sym${formatted.substring(1)}';
      }
      return '$sym $formatted';
    }
    return '$formatted $sym';
  }

  String _formatCompactAmount(double value) {
    final formatted = value.formatSumCustom(roundUp: isRoundUp);
    final sym = currencySymbol;
    if (sym == null || sym.isEmpty) return formatted;
    if (sym == '\$' || sym == '€' || sym == '£') {
      return '$sym$formatted';
    }
    return '$formatted $sym';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = AppColors.neutralSecondary(context);
    final accent = AppColors.brandAccent(context);
    final primaryText = isDark ? Colors.white : const Color(0xFF0F172A);

    final bgGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F1512),
              Color(0xFF0B1110),
              Color(0xFF0E1418),
            ],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFF3FBF6),
            ],
          );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: bgGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? accent.withValues(alpha: 0.22)
              : accent.withValues(alpha: 0.18),
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push(AppRoute.analytics.path),
            splashColor: accent.withValues(alpha: 0.08),
            highlightColor: accent.withValues(alpha: 0.04),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _SparklineWavePainter(
                      accentColor: accent,
                      isDark: isDark,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left: Hero Balance
                      Expanded(
                        flex: 5,
                        child: MergeSemantics(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  showBalance
                                      ? _formatAmount(total.total)
                                      : '••••',
                                  semanticsLabel: showBalance
                                      ? _formatAmount(total.total)
                                      : l10n.balanceHidden,
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.6,
                                    color: primaryText,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.totalSum,
                                style: AppTextStyle.text12w400(
                                  color: secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Right: Income & Expenses
                      Expanded(
                        flex: 6,
                        child: Row(
                          children: [
                            Expanded(
                              child: _metricColumn(
                                context,
                                value: showBalance
                                    ? _formatCompactAmount(total.income)
                                    : '••••',
                                semanticValue: showBalance
                                    ? _formatCompactAmount(total.income)
                                    : l10n.balanceHidden,
                                label: l10n.incomesSum,
                                icon: Icons.arrow_upward_rounded,
                                iconColor: AppColors.incomeOnSurface(context),
                                valueColor: primaryText,
                                secondary: secondary,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 36,
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.1)
                                  : Colors.black.withValues(alpha: 0.08),
                            ),
                            Expanded(
                              child: _metricColumn(
                                context,
                                value: showBalance
                                    ? _formatCompactAmount(total.expense.abs())
                                    : '••••',
                                semanticValue: showBalance
                                    ? _formatCompactAmount(total.expense.abs())
                                    : l10n.balanceHidden,
                                label: l10n.expensesSum,
                                icon: Icons.arrow_downward_rounded,
                                iconColor: AppColors.expenseAccent(context),
                                valueColor: primaryText,
                                secondary: secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _metricColumn(
    BuildContext context, {
    required String value,
    required String semanticValue,
    required String label,
    required IconData icon,
    required Color iconColor,
    required Color valueColor,
    required Color secondary,
  }) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: iconColor),
            const SizedBox(width: 3),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  semanticsLabel: semanticValue,
                  style: AppTextStyle.text14w600(color: valueColor),
                  maxLines: 1,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Text(
            label,
            style: AppTextStyle.text12w400(color: secondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

class _SparklineWavePainter extends CustomPainter {
  const _SparklineWavePainter({
    required this.accentColor,
    required this.isDark,
  });

  final Color accentColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft emerald radial glow in top-right behind the peak
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.65, -0.7),
        radius: 0.9,
        colors: [
          accentColor.withValues(alpha: isDark ? 0.28 : 0.14),
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), glowPaint);

    // Smooth rising wave curve across the top-right half (matching image_2.png)
    final path = Path()
      ..moveTo(w * 0.25, h * 0.85)
      ..cubicTo(w * 0.42, h * 0.62, w * 0.48, h * 0.28, w * 0.58, h * 0.34)
      ..cubicTo(w * 0.68, h * 0.40, w * 0.76, h * 0.06, w * 0.84, h * 0.08)
      ..cubicTo(w * 0.92, h * 0.10, w * 0.96, h * 0.26, w, h * 0.30);

    // Gradient fill beneath the wave
    final fillPath = Path.from(path)
      ..lineTo(w, h)
      ..lineTo(w * 0.25, h)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          accentColor.withValues(alpha: isDark ? 0.22 : 0.12),
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(fillPath, fillPaint);

    // Glowing stroke line
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [
          accentColor.withValues(alpha: 0.0),
          accentColor.withValues(alpha: isDark ? 0.85 : 0.6),
          accentColor.withValues(alpha: isDark ? 0.5 : 0.35),
        ],
        stops: const [0.0, 0.65, 1.0],
      ).createShader(Rect.fromLTWH(w * 0.25, 0, w * 0.75, h));
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklineWavePainter oldDelegate) =>
      oldDelegate.accentColor != accentColor || oldDelegate.isDark != isDark;
}
