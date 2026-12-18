import 'package:material_ui/material_ui.dart';
import 'package:pecunia/widgets/floating_bottom_nav.dart';

class HomeBottomOverlay extends StatelessWidget {
  const HomeBottomOverlay({super.key});

  @override
  Widget build(BuildContext context) =>
      const FloatingBottomNav(activeTab: FloatingNavTab.home);
}
