import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/analytics/widgets/analytics_graph.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';

class AnalyticsTopOverlay extends ConsumerWidget {
  const AnalyticsTopOverlay({
    super.key,
    required this.fadeHeight,
    this.onPeriodTap,
    this.onPeriodLongPress,
  });

  final double fadeHeight;
  final VoidCallback? onPeriodTap;
  final VoidCallback? onPeriodLongPress;

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final periodStr = _capitalize(
      ref.watch(analyticsNotifierProvider.select((s) => s.periodStr(locale))),
    );
    final baseColor = AppColors.overlayBase(context);
    final panelColor = AppColors.panel(context);
    final isLoading = ref.watch(
      analyticsNotifierProvider.select((s) => s.isLoading),
    );
    final isCustomRange = ref.watch(
      analyticsNotifierProvider.select((s) => s.customRange != null),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColoredBox(
          color: panelColor,
          child: Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Container(
                  height: 40,
                  constraints: const BoxConstraints(
                    minWidth: 220,
                    maxWidth: 300,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated(context),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isCustomRange
                          ? AppColors.brandAccent(context).withValues(alpha: 0.45)
                          : AppColors.cardBorder(context),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          size: 20,
                        ),
                        tooltip: l10n.analyticsPrevPeriod,
                        onPressed: () {
                          AppHaptics.selection();
                          ref
                              .read(analyticsNotifierProvider.notifier)
                              .shiftPeriod(-1);
                        },
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: onPeriodTap,
                          onLongPress: onPeriodLongPress,
                          borderRadius: BorderRadius.circular(14),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                l10n.analyticsCategoryPeriod(periodStr),
                                style: AppTextStyle.text15w600(
                                  color: isCustomRange
                                      ? AppColors.brandAccent(context)
                                      : null,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                        icon: const Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                        ),
                        tooltip: l10n.analyticsNextPeriod,
                        onPressed: () {
                          AppHaptics.selection();
                          ref
                              .read(analyticsNotifierProvider.notifier)
                              .shiftPeriod(1);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (isLoading)
          LinearProgressIndicator(
            minHeight: 2,
            backgroundColor: Colors.transparent,
            color: AppColors.brandAccent(context),
          ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [panelColor, baseColor.withValues(alpha: 0.0)],
              ),
            ),
            child: SizedBox(height: fadeHeight, width: double.infinity),
          ),
        ),
      ],
    );
  }
}

class AnalyticsGraphSection extends ConsumerWidget {
  const AnalyticsGraphSection({
    super.key,
    this.graphHeight = 216,
  });

  final double graphHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final category = ref.watch(
      analyticsNotifierProvider.select((s) => s.category),
    );
    if (category.isEmpty) {
      return const SizedBox.shrink();
    }

    final filter = ref.watch(analyticsNotifierProvider.select((s) => s.filter));
    final total = ref.watch(analyticsNotifierProvider.select((s) => s.total));
    final isLoading = ref.watch(
      analyticsNotifierProvider.select((s) => s.isLoading),
    );
    final accent = AppColors.brandAccent(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: SizedBox(
        height: graphHeight,
        width: double.infinity,
        child: Stack(
          children: [
            // Full-width ambient wave with soft top & bottom fade
            Positioned.fill(
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.white,
                    Colors.white,
                    Colors.transparent,
                  ],
                  stops: [0.0, 0.22, 0.78, 1.0],
                ).createShader(bounds),
                blendMode: BlendMode.dstIn,
                child: CustomPaint(
                  painter: _AmbientWavePainter(
                    accentColor: accent,
                    isDark: isDark,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: isLoading ? 0.55 : 1.0,
                duration: const Duration(milliseconds: 180),
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragEnd: (details) {
                    if (details.primaryVelocity == null) return;
                    if (details.primaryVelocity! < 0) {
                      AppHaptics.selection();
                      ref
                          .read(analyticsNotifierProvider.notifier)
                          .shiftPeriod(1);
                    } else if (details.primaryVelocity! > 0) {
                      AppHaptics.selection();
                      ref
                          .read(analyticsNotifierProvider.notifier)
                          .shiftPeriod(-1);
                    }
                  },
                  child: AnalyticsGraph(
                    data: category,
                    filter: filter,
                    totalSum: total,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientWavePainter extends CustomPainter {
  const _AmbientWavePainter({
    required this.accentColor,
    required this.isDark,
  });

  final Color accentColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Left & right atmospheric emerald radial glows
    final leftGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.85, 0.0),
        radius: 0.8,
        colors: [
          accentColor.withValues(alpha: isDark ? 0.20 : 0.09),
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), leftGlow);

    final rightGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.85, -0.25),
        radius: 0.85,
        colors: [
          accentColor.withValues(alpha: isDark ? 0.24 : 0.11),
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), rightGlow);

    // 2. Secondary background wave (soft crossing curve)
    final secondaryWave = Path()
      ..moveTo(0, h * 0.56)
      ..cubicTo(w * 0.18, h * 0.28, w * 0.34, h * 0.52, w * 0.52, h * 0.72)
      ..cubicTo(w * 0.70, h * 0.90, w * 0.84, h * 0.62, w, h * 0.44);

    final secondaryFill = Path.from(secondaryWave)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(
      secondaryFill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accentColor.withValues(alpha: isDark ? 0.10 : 0.05),
            accentColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, h * 0.25, w, h * 0.75)),
    );

    canvas.drawPath(
      secondaryWave,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          colors: [
            accentColor.withValues(alpha: isDark ? 0.35 : 0.18),
            accentColor.withValues(alpha: isDark ? 0.12 : 0.06),
            accentColor.withValues(alpha: isDark ? 0.30 : 0.14),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // 3. Primary foreground wave (sweeping up-right with glow + highlight)
    final primaryWave = Path()
      ..moveTo(0, h * 0.46)
      ..cubicTo(w * 0.16, h * 0.42, w * 0.30, h * 0.80, w * 0.50, h * 0.78)
      ..cubicTo(w * 0.72, h * 0.76, w * 0.82, h * 0.24, w, h * 0.14);

    final primaryFill = Path.from(primaryWave)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(
      primaryFill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accentColor.withValues(alpha: isDark ? 0.16 : 0.08),
            accentColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, h * 0.14, w, h * 0.86)),
    );

    // Soft outer bloom around primary wave
    canvas.drawPath(
      primaryWave,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
        ..shader = LinearGradient(
          colors: [
            accentColor.withValues(alpha: isDark ? 0.28 : 0.12),
            accentColor.withValues(alpha: isDark ? 0.08 : 0.04),
            accentColor.withValues(alpha: isDark ? 0.42 : 0.18),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Crisp highlight line on top
    canvas.drawPath(
      primaryWave,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            accentColor.withValues(alpha: isDark ? 0.48 : 0.25),
            accentColor.withValues(alpha: isDark ? 0.18 : 0.08),
            accentColor.withValues(alpha: isDark ? 0.75 : 0.38),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
  }

  @override
  bool shouldRepaint(covariant _AmbientWavePainter oldDelegate) =>
      oldDelegate.accentColor != accentColor || oldDelegate.isDark != isDark;
}
