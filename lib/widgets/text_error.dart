import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';

class TextError extends StatelessWidget {
  const TextError({super.key, required this.text});

  final String? text;

  @override
  Widget build(BuildContext context) => text == null || text!.isEmpty
      ? const SizedBox.shrink()
      : Semantics(
          liveRegion: true,
          child: Text(
            text!,
            style: AppTextStyle.text14w400(
              color: AppColors.errorOnSurface(context),
            ),
            textAlign: TextAlign.center,
          ),
        );
}
