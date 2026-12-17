import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';

class TransactionFormHeader extends StatelessWidget {
  const TransactionFormHeader({
    super.key,
    required this.title,
    required this.isEditing,
    required this.onClose,
    required this.onDelete,
  });

  final String title;
  final bool isEditing;
  final VoidCallback onClose;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final titleColor = AppColors.onSurface(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Tooltip(
            message: MaterialLocalizations.of(context).closeButtonTooltip,
            child: Material(
              color: AppColors.surfaceContainerLowest(context),
              shape: CircleBorder(
                side: BorderSide(color: AppColors.outlineVariant(context)),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onClose,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Icons.close_rounded, size: 20, color: titleColor),
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyle.titleLg(color: titleColor),
            ),
          ),
          SizedBox(
            width: 40,
            height: 40,
            child: isEditing
                ? Tooltip(
                    message: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                    child: Material(
                      color: AppColors.surfaceContainerLowest(context),
                      shape: CircleBorder(
                        side: BorderSide(
                          color: AppColors.outlineVariant(context),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onDelete,
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: AppColors.errorOnSurface(context),
                        ),
                      ),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
