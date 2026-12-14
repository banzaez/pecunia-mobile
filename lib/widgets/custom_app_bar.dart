import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key, required this.title, this.actions});

  final String title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => AppBar(
    leading: context.canPop()
        ? IconButton(
            onPressed: () => context.pop(),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_ios_new),
          )
        : null,
    title: Text(title),
    centerTitle: true,
    actions: actions,
  );

  @override
  Size get preferredSize => const Size.fromHeight(60);
}
