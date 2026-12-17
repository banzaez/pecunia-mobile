import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/fields/app_search_field.dart';

/// Full-width search AppBar matching the main screen's search mode.
class SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SearchAppBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onClose,
    this.onChanged,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback onClose;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppBar(
      toolbarHeight: 64,
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      backgroundColor: AppColors.surface(context),
      title: Row(
        children: [
          Expanded(
            child: AppSearchField(
              controller: controller,
              hint: hintText,
              autofocus: autofocus,
              onChanged: onChanged,
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onClose,
            child: Text(
              l10n.bottomSheetClose,
              style: AppTextStyle.labelMd(color: AppColors.primary(context)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(64);
}
