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
    this.balanceHistory = const [],
  });

  final AnalyticsTotal total;
  final bool isRoundUp;
  final bool showBalance;
  final String? currencySymbol;
  final List<double> balanceHistory;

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
    final negativeAccent = AppColors.expenseAccent(context);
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
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _SparklineWavePainter(
                        points: showBalance ? balanceHistory : const [],
                        accentColor: accent,
                        negativeColor: negativeAccent,
                        isDark: isDark,
                      ),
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
    required this.points,
    required this.accentColor,
    required this.negativeColor,
    required this.isDark,
  });

  final List<double> points;
  final Color accentColor;
  final Color negativeColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    if (points.length < 2) {
      _paintFallbackWave(canvas, w, h);
      return;
    }

    final isNegative = points.last < points.first - 1e-6;
    final lineColor = isNegative ? negativeColor : accentColor;

    var minVal = points.first;
    var maxVal = points.first;
    for (final v in points) {
      if (v < minVal) minVal = v;
      if (v > maxVal) maxVal = v;
    }
    final span = maxVal - minVal;

    const startX = 0.0;
    final endX = w - 8.0;
    final topY = h * 0.16;
    final bottomY = h * 0.84;
    final flatY = h * 0.62;

    final offsets = List<Offset>.generate(points.length, (i) {
      final t = i / (points.length - 1);
      final x = startX + t * (endX - startX);
      final y = span < 1e-6
          ? flatY
          : bottomY - ((points[i] - minVal) / span) * (bottomY - topY);
      return Offset(x, y);
    });

    final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 0; i < offsets.length - 1; i++) {
      final p0 = offsets[i];
      final p1 = offsets[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final last = offsets.last;
    final glowCenter = Alignment(
      (last.dx / w) * 2 - 1,
      (last.dy / h) * 2 - 1,
    );
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: glowCenter,
        radius: 0.85,
        colors: [
          lineColor.withValues(alpha: isDark ? 0.24 : 0.12),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), glowPaint);

    final fillPath = Path.from(path)
      ..lineTo(last.dx, h)
      ..lineTo(offsets.first.dx, h)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: isDark ? 0.20 : 0.11),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = LinearGradient(
        colors: [
          lineColor.withValues(alpha: isDark ? 0.08 : 0.05),
          lineColor.withValues(alpha: isDark ? 0.55 : 0.38),
          lineColor.withValues(alpha: isDark ? 0.85 : 0.65),
        ],
        stops: const [0.0, 0.35, 1.0],
      ).createShader(Rect.fromLTWH(startX, 0, endX - startX, h));
    canvas.drawPath(path, strokePaint);

    // Subtle glowing dot at the period end balance
    canvas.drawCircle(
      last,
      5.0,
      Paint()..color = lineColor.withValues(alpha: isDark ? 0.28 : 0.20),
    );
    canvas.drawCircle(
      last,
      2.3,
      Paint()..color = lineColor.withValues(alpha: isDark ? 0.95 : 0.85),
    );
  }

  void _paintFallbackWave(Canvas canvas, double w, double h) {
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.65, -0.7),
        radius: 0.9,
        colors: [
          accentColor.withValues(alpha: isDark ? 0.20 : 0.10),
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), glowPaint);

    final y = h * 0.62;
    final path = Path()
      ..moveTo(0, y)
      ..lineTo(w, y);
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = LinearGradient(
        colors: [
          accentColor.withValues(alpha: 0.0),
          accentColor.withValues(alpha: isDark ? 0.35 : 0.22),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklineWavePainter oldDelegate) {
    if (oldDelegate.accentColor != accentColor ||
        oldDelegate.negativeColor != negativeColor ||
        oldDelegate.isDark != isDark ||
        oldDelegate.points.length != points.length) {
      return true;
    }
    for (var i = 0; i < points.length; i++) {
      if (oldDelegate.points[i] != points[i]) return true;
    }
    return false;
  }
}
