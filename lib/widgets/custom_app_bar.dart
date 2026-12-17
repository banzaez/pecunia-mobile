import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.showBackButton = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final canPop =
        showBackButton &&
        (GoRouter.maybeOf(context)?.canPop() ?? Navigator.canPop(context));
    return AppBar(
      toolbarHeight: 64,
      leadingWidth: 64,
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.surface(context),
      leading: canPop
          ? Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Center(
                child: HomeHeaderButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () {
                    final router = GoRouter.maybeOf(context);
                    if (router != null && router.canPop()) {
                      router.pop();
                    } else {
                      Navigator.of(context).maybePop();
                    }
                  },
                ),
              ),
            )
          : null,
      title: subtitle == null
          ? Text(
              title,
              style: AppTextStyle.titleLg(color: AppColors.onSurface(context)),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.titleLg(
                    color: AppColors.onSurface(context),
                  ),
                ),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.bodySm(
                    color: AppColors.onSurfaceVariant(context),
                  ),
                ),
              ],
            ),
      centerTitle: true,
      actions: actions != null
          ? [
              ...actions!,
              const SizedBox(width: 8),
            ]
          : null,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(64);
}
