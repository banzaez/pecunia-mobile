import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics_total.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_double.dart';

class TotalHeader extends StatelessWidget {
  const TotalHeader({
    super.key,
    required this.total,
    required this.previousLabel,
    this.previousExpense,
    required this.periodLabel,
    required this.onAnalytics,
    required this.isRoundUp,
    required this.showBalance,
    required this.onToggleBalance,
    this.currencySymbol,
    this.footer,
    this.balanceHistory = const [],
  });

  final Widget? footer;
  final AnalyticsTotal total;
  final double? previousExpense;
  final String previousLabel;
  final String periodLabel;
  final VoidCallback onAnalytics;
  final bool isRoundUp;
  final bool showBalance;
  final VoidCallback onToggleBalance;
  final String? currencySymbol;
  final List<double> balanceHistory;

  String _formatAmount(double value, {bool symbolPrefix = true}) =>
      value.abs().formatCurrency(
        currencySymbol,
        roundUp: isRoundUp,
        symbolPrefix: symbolPrefix,
        sign: value < 0 ? '−' : null,
      );

  String _formatCompactAmount(double value, {String prefix = ''}) =>
      value.formatCurrency(currencySymbol, roundUp: isRoundUp, sign: prefix);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final compact = MediaQuery.sizeOf(context).height < 700;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final primary = AppColors.primary(context);
    final outlineVariant = AppColors.outlineVariant(context);
    final incomeColor = AppColors.incomeOnSurface(context);
    final expenseColor = AppColors.expenseAccent(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: outlineVariant),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: AppRadius.lgAll,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, compact ? 10 : 14, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top row: Balance label + hide toggle + Analytics link
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            l10n.totalSum,
                            style: AppTextStyle.bodySm(color: onSurfaceVariant),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: onToggleBalance,
                          borderRadius: AppRadius.fullAll,
                          child: SizedBox(
                            width: 38,
                            height: 36,
                            child: Icon(
                              showBalance
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 16,
                              color: onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: onAnalytics,
                      borderRadius: AppRadius.fullAll,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.analyticsTitle,
                                style: AppTextStyle.labelMd(color: primary),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 15,
                              color: primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              // Hero Balance + subtle non-overlapping sparkline
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: showBalance
                          ? AnimatedSwitcher(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 180),
                              child: Text(
                                _formatAmount(total.total),
                                key: ValueKey(_formatAmount(total.total)),
                                style: AppTextStyle.displayLgMobile(
                                  color: onSurface,
                                ),
                              ),
                            )
                          : Text(
                              '••••',
                              semanticsLabel: l10n.balanceHidden,
                              style: AppTextStyle.displayLgMobile(
                                color: onSurface,
                              ),
                            ),
                    ),
                  ),
                  if (showBalance &&
                      balanceHistory.length >= 2 &&
                      MediaQuery.sizeOf(context).width >= 360 &&
                      MediaQuery.textScalerOf(context).scale(12) < 17) ...[
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 104,
                      height: 36,
                      child: IgnorePointer(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _SparklineWavePainter(
                              points: balanceHistory,
                              accentColor: incomeColor,
                              negativeColor: expenseColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (!compact) ...[const SizedBox(height: 12), _metrics(context)],
              if (compact ||
                  footer != null ||
                  (showBalance && (previousExpense ?? 0) > 0))
                Material(
                  type: MaterialType.transparency,
                  child: ExpansionTile(
                    key: const PageStorageKey('homeSummary'),
                    tilePadding: EdgeInsets.zero,
                    shape: const Border(),
                    collapsedShape: const Border(),
                    leading: Icon(
                      Icons.calendar_month_outlined,
                      size: 20,
                      color: primary,
                    ),
                    title: Text(
                      l10n.monthPlanTitle,
                      style: AppTextStyle.titleMd(color: onSurface),
                    ),
                    children: [
                      if (compact) _metrics(context),
                      if (showBalance && (previousExpense ?? 0) > 0)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 8),
                            child: Text(
                              '${l10n.expensesSum} · $previousLabel · ${_formatAmount(previousExpense!)}',
                              style: AppTextStyle.bodySm(
                                color: onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ?footer,
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metrics(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final outlineVariant = AppColors.outlineVariant(context);
    final incomeColor = AppColors.incomeOnSurface(context);
    final expenseColor = AppColors.expenseAccent(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: outlineVariant, width: 1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                periodLabel,
                style: AppTextStyle.labelMd(color: onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, box) {
                  final income = _SummaryMetric(
                    icon: Icons.south_west_rounded,
                    iconBg: AppColors.incomeContainerColor(context),
                    iconColor: AppColors.onIncomeContainerColor(context),
                    label: l10n.incomesSum,
                    value: showBalance
                        ? _formatCompactAmount(total.income, prefix: '+')
                        : '••••',
                    semanticValue: showBalance
                        ? _formatCompactAmount(total.income, prefix: '+')
                        : l10n.balanceHidden,
                    valueColor: incomeColor,
                  );
                  final expense = _SummaryMetric(
                    icon: Icons.north_east_rounded,
                    iconBg: AppColors.expenseContainerColor(context),
                    iconColor: AppColors.onExpenseContainerColor(context),
                    label: l10n.expensesSum,
                    value: showBalance
                        ? _formatCompactAmount(total.expense.abs(), prefix: '−')
                        : '••••',
                    semanticValue: showBalance
                        ? _formatCompactAmount(total.expense.abs(), prefix: '−')
                        : l10n.balanceHidden,
                    valueColor: expenseColor,
                  );
                  if (box.maxWidth <
                      MediaQuery.textScalerOf(context).scale(12) * 23) {
                    return Column(
                      children: [income, const SizedBox(height: 10), expense],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: income),
                      const SizedBox(width: 12),
                      Expanded(child: expense),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.semanticValue,
    required this.valueColor,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;
  final String semanticValue;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.bodySm(
                    color: AppColors.onSurfaceVariant(context),
                  ),
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    semanticsLabel: semanticValue,
                    maxLines: 1,
                    style: AppTextStyle.monoMd(color: valueColor),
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

class _SparklineWavePainter extends CustomPainter {
  const _SparklineWavePainter({
    required this.points,
    required this.accentColor,
    required this.negativeColor,
  });

  final List<double> points;
  final Color accentColor;
  final Color negativeColor;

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

    var minV = points.first;
    var maxV = points.first;
    for (final v in points) {
      if (v < minV) minV = v;
      if (v > maxV) maxV = v;
    }
    final range = (maxV - minV).abs();
    final isFlat = range < 1e-6;

    final topPad = h * 0.18;
    final bottomPad = h * 0.14;
    final usableH = h - topPad - bottomPad;

    final coords = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final t = i / (points.length - 1);
      final x = t * w;
      final norm = isFlat ? 0.5 : (points[i] - minV) / range;
      final y = h - bottomPad - norm * usableH;
      coords.add(Offset(x, y));
    }

    final strokePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (var i = 0; i < coords.length - 1; i++) {
      final p0 = coords[i];
      final p1 = coords[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      strokePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(strokePath)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.10),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final strokePaint = Paint()
      ..color = lineColor.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(strokePath, strokePaint);
  }

  void _paintFallbackWave(Canvas canvas, double w, double h) {
    final strokePath = Path()
      ..moveTo(0, h * 0.76)
      ..cubicTo(w * 0.18, h * 0.65, w * 0.32, h * 0.48, w * 0.52, h * 0.50)
      ..cubicTo(w * 0.70, h * 0.52, w * 0.84, h * 0.28, w, h * 0.22);

    final fillPath = Path.from(strokePath)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          accentColor.withValues(alpha: 0.08),
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final strokePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(strokePath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklineWavePainter oldDelegate) {
    if (oldDelegate.points.length != points.length ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.negativeColor != negativeColor) {
      return true;
    }
    for (var i = 0; i < points.length; i++) {
      if (oldDelegate.points[i] != points[i]) return true;
    }
    return false;
  }
}
