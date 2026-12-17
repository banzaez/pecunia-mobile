import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/widgets/app_bottom_sheet/app_bottom_sheet_layout.dart';
import 'package:pecunia/widgets/app_bottom_sheet/bottom_sheet_handle.dart';

Future<T?> appBottomSheet<T>(
  BuildContext context,
  Widget child, {
  bool edgeToEdge = false,
}) async =>
    showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.sheetBackground(context),
      barrierColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.black.withValues(alpha: 0.7)
          : Colors.black54,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        side: BorderSide(color: AppColors.cardBorder(context)),
      ),
      isScrollControlled: true,
      useSafeArea: false,
      enableDrag: true,
      builder: (sheetContext) {
        final mediaQuery = MediaQuery.of(sheetContext);
        final viewInsets = mediaQuery.viewInsets;
        final maxHeight = mediaQuery.size.height * 0.85 - viewInsets.bottom;

        return AnimatedPadding(
          padding: AppBottomSheetLayout.keyboardPadding(sheetContext),
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: maxHeight.clamp(160, double.infinity),
            ),
            child: Padding(
              padding: AppBottomSheetLayout.safePadding(
                sheetContext,
                horizontal: edgeToEdge
                    ? 0
                    : AppBottomSheetLayout.horizontalInset,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BottomSheetHandle(),
                  const SizedBox(height: 8),
                  Flexible(child: child),
                ],
              ),
            ),
          ),
        );
      },
    );
