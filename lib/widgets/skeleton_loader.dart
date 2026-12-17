import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/util/app_spaces.dart';

/// Pulsing skeleton placeholder box.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 12,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = AppColors.cardBorder(context);
    return FadeTransition(
      opacity: Tween<double>(
        begin: 0.35,
        end: 0.8,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
      ),
    );
  }
}

/// Skeleton list mimicking transaction rows while loading.
class TransactionsSkeletonList extends StatelessWidget {
  const TransactionsSkeletonList({
    super.key,
    this.itemCount = 6,
    this.topPadding = 12,
    this.shrinkWrap = false,
  });

  final int itemCount;
  final double topPadding;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, topPadding, 16, 24),
      itemCount: itemCount,
      separatorBuilder: (_, _) => AppSpaces.v12,
      itemBuilder: (_, _) => const _TransactionSkeletonRow(),
    );
  }
}

class _TransactionSkeletonRow extends StatelessWidget {
  const _TransactionSkeletonRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated(context),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.cardBorder(context)),
      ),
      child: Row(
        children: [
          const SkeletonBox(width: 42, height: 42, borderRadius: AppRadius.md),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SkeletonBox(width: 120, height: 14, borderRadius: AppRadius.sm),
                SizedBox(height: 6),
                SkeletonBox(width: 80, height: 11, borderRadius: AppRadius.sm),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const SkeletonBox(width: 64, height: 16, borderRadius: AppRadius.sm),
        ],
      ),
    );
  }
}

/// Skeleton screen shown during initial HomeScreen startup.
class HomeSkeletonScreen extends StatelessWidget {
  const HomeSkeletonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  SkeletonBox(
                    width: 42,
                    height: 42,
                    borderRadius: AppRadius.full,
                  ),
                  SkeletonBox(
                    width: 120,
                    height: 22,
                    borderRadius: AppRadius.full,
                  ),
                  SkeletonBox(
                    width: 42,
                    height: 42,
                    borderRadius: AppRadius.full,
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SkeletonBox(height: 104, borderRadius: AppRadius.xl),
            ),
            AppSpaces.v12,
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SkeletonBox(height: 40, borderRadius: AppRadius.xl),
            ),
            AppSpaces.v12,
            const Expanded(child: TransactionsSkeletonList(topPadding: 4)),
          ],
        ),
      ),
    );
  }
}
