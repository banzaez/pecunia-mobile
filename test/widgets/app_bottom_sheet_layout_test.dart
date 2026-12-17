import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/widgets/app_bottom_sheet/app_bottom_sheet_layout.dart';

void main() {
  testWidgets('safePadding omits viewPadding and extraBottomInset when keyboard is open', (
    tester,
  ) async {
    late EdgeInsets closedPadding;
    late EdgeInsets openPadding;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          viewPadding: EdgeInsets.only(bottom: 34),
          padding: EdgeInsets.only(bottom: 34),
        ),
        child: Builder(
          builder: (context) {
            closedPadding = AppBottomSheetLayout.safePadding(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(
      closedPadding.bottom,
      AppBottomSheetLayout.horizontalInset +
          34 +
          AppBottomSheetLayout.extraBottomInset,
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          viewPadding: EdgeInsets.only(bottom: 34),
          viewInsets: EdgeInsets.only(bottom: 300),
          padding: EdgeInsets.zero,
        ),
        child: Builder(
          builder: (context) {
            openPadding = AppBottomSheetLayout.safePadding(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(openPadding.bottom, 0);
  });
}
