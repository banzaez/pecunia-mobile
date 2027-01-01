import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/plan/plan_screen.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';

enum Shortcut {
  analytics(Icons.pie_chart_outline),
  lists(Icons.checklist_rounded),
  loans(Icons.credit_card),
  goals(Icons.savings_outlined),
  budget(Icons.tune_rounded),
  recurring(Icons.repeat_rounded);

  const Shortcut(this.icon);
  final IconData icon;
  String label(AppLocalizations l) => switch (this) {
    analytics => l.analyticsTitle,
    lists => l.listsTitle,
    loans => l.loansTitle,
    goals => l.planGoals,
    budget => l.budgetMonthlyLimit,
    recurring => l.recurringTitle,
  };
  void open(BuildContext context, WidgetRef ref) {
    switch (this) {
      case lists:
        context.go(AppRoute.lists.path);
      case loans:
        context.go(AppRoute.loans.path);
      case recurring:
        context.push(AppRoute.recurring.path);
      case goals:
        final wallet = ref.read(homeNotifierProvider).currentWallet;
        if (wallet != null) openPlan(context, wallet, goals: true);
      case analytics:
      case budget:
        final notifier = ref.read(analyticsNotifierProvider.notifier);
        if (this == budget) notifier.setFilter(AnalyticsFilter.expenses);
        notifier.setDate(DateTime.now(), DateType.month);
        context.push(AppRoute.analytics.path, extra: this == budget);
    }
  }
}

class ShortcutsNotifier extends Notifier<List<Shortcut>> {
  @override
  List<Shortcut> build() {
    final names =
        ref.watch(sharedPreferencesProvider).getStringList('nav.shortcuts') ??
        [];
    final saved = [
      for (final name in names) ...Shortcut.values.where((s) => s.name == name),
    ];
    return saved.toSet().length == 2 && saved.length == 2
        ? saved
        : [Shortcut.lists, Shortcut.loans];
  }

  Future<void> save(List<Shortcut> items) async {
    if (items.length != 2 || items.toSet().length != 2) return;
    state = List.unmodifiable(items);
    await ref
        .read(sharedPreferencesProvider)
        .setStringList('nav.shortcuts', items.map((s) => s.name).toList());
  }
}

final shortcutsProvider = NotifierProvider<ShortcutsNotifier, List<Shortcut>>(
  ShortcutsNotifier.new,
);

class ShortcutSettings extends ConsumerWidget {
  const ShortcutSettings({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final slots = ref.watch(shortcutsProvider);
    return ExpansionTile(
      leading: Icon(
        Icons.dashboard_customize_outlined,
        size: 20,
        color: Theme.of(context).colorScheme.primary,
      ),
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text(l.uxNav),
      subtitle: Text(slots.map((s) => s.label(l)).join(' · ')),
      children: [
        for (var i = 0; i < 2; i++)
          ListTile(
            leading: Text('${i + 1}'),
            title: DropdownButton<Shortcut>(
              isExpanded: true,
              value: slots[i],
              items: [
                for (final s in Shortcut.values)
                  DropdownMenuItem(value: s, child: Text(s.label(l))),
              ],
              onChanged: (item) {
                if (item == null) return;
                final next = [...slots];
                if (next[1 - i] == item) next[1 - i] = slots[i];
                next[i] = item;
                ref.read(shortcutsProvider.notifier).save(next);
              },
            ),
          ),
      ],
    );
  }
}
