import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';

/// Standard inline search field (tonal fill, leading search icon).
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.autofocus = false,
    this.compact = false,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final bool autofocus;
  final bool compact;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: AppTextStyle.bodyMd(color: AppColors.onSurface(context)),
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        prefixIcon: Icon(Icons.search_rounded, size: compact ? 18 : 20),
        prefixIconConstraints: compact
            ? const BoxConstraints(minWidth: 36, minHeight: 38)
            : null,
        contentPadding: compact
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 9)
            : null,
        filled: true,
        fillColor: AppColors.surfaceContainerLow(context),
        border: OutlineInputBorder(
          borderRadius: compact ? AppRadius.fullAll : AppRadius.mdAll,
          borderSide: BorderSide.none,
        ),
      ),
    );
    if (!compact) return field;
    return SizedBox(height: 38, child: field);
  }
}
