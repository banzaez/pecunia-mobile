import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/empty_state_view.dart';
import 'package:pecunia/widgets/floating_bottom_nav.dart';

class ListsScreen extends StatelessWidget {
  const ListsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final systemBottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: CustomAppBar(title: l10n.listsTitle, showBackButton: false),
      body: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(bottom: systemBottom + 96),
              child: EmptyStateView(
                icon: Icons.checklist_rounded,
                title: l10n.shoppingListsTitle,
                subtitle: l10n.listsPlaceholderSubtitle,
                accentColor: AppColors.primary(context),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingBottomNav(activeTab: FloatingNavTab.lists),
          ),
        ],
      ),
    );
  }
}
