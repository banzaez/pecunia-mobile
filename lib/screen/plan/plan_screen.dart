import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/plan/plan_data.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/fields/number_field.dart';

String _money(int cents, Wallet wallet) =>
    (cents / 100).formatCurrency(wallet.currency?.symbol);

const _icons = [
  Icons.savings_outlined,
  Icons.flight_takeoff,
  Icons.home_outlined,
  Icons.directions_car_outlined,
  Icons.laptop,
  Icons.school_outlined,
  Icons.favorite_outline,
  Icons.beach_access,
];
const _colors = [
  Colors.teal,
  Colors.indigo,
  Colors.orange,
  Colors.purple,
  Colors.blue,
  Colors.green,
  Colors.pink,
  Colors.cyan,
];
String _free(AppLocalizations l, int cents, Wallet w) =>
    '${cents < 0 ? l.uxShort : l.planFree} · ≈ ${_money(cents.abs(), w)}';
Future<void> openPlan(
  BuildContext context,
  Wallet wallet, {
  bool goals = false,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => _PlanScreen(wallet, (
      id: wallet.id,
      currency: wallet.currency?.code,
    ), goals),
  ),
);

class PlanButton extends ConsumerWidget {
  const PlanButton(this.wallet, {super.key, this.visible = true});
  final bool visible;
  final Wallet wallet;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final account = (id: wallet.id, currency: wallet.currency?.code);
    final plan = ref.watch(planProvider(account)).value;
    final goal = plan?.goals.where((g) => g.saved < g.target).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => openPlan(context, wallet),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        MaterialLocalizations.of(context)
                            .formatMonthYear(plan?.today ?? DateTime.now()),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        !visible
                            ? '${l.planFree} · ••••'
                            : plan == null
                            ? l.planFree
                            : _free(l, plan.available, wallet),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: visible && (plan?.available ?? 0) < 0
                              ? AppColors.error
                              : null,
                        ),
                      ),
                      if (visible && plan != null && plan.available > 0)
                        Text(
                          '${l.planDaily} ≈ ${_money(plan.daily, wallet)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
        if (visible && goal != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: LinearProgressIndicator(
              value: goal.saved / goal.target,
              color: _colors[goal.style ~/ 8 % 8],
            ),
          ),
        InkWell(
          onTap: () => openPlan(context, wallet, goals: true),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Icon(
                  !visible || goal == null
                      ? Icons.savings_outlined
                      : _icons[goal.style % 8],
                  size: 20,
                  color: visible && goal != null
                      ? _colors[goal.style ~/ 8 % 8]
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(l.planGoals)),
                if (visible && goal != null)
                  Flexible(
                    child: Text(
                      '${goal.name} · ${(100 * goal.saved / goal.target).floor()}%',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PlanScreen extends ConsumerWidget {
  const _PlanScreen(this.wallet, this.account, this.goalsFirst);
  final Wallet wallet;
  final Account account;
  final bool goalsFirst;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(planProvider(account));
    final dates = MaterialLocalizations.of(context);
    String money(int value) => _money(value, wallet);
    Future<void> write(Future<void> Function(GoalStore) change) async {
      if (!context.mounted) return;
      try {
        await change(GoalStore(ref.read(sqlProviderProvider).database));
        if (context.mounted) ref.invalidate(planProvider(account));
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l.uxFail)));
        }
      }
    }

    Future<void> adjust(Goal goal, bool release) async {
      final limit = release ? goal.saved : goal.target - goal.saved;
      final result = await showDialog<_Input>(
        context: context,
        builder: (_) => _GoalDialog(
          wallet,
          release ? l.planRelease : l.planDeposit,
          limit: limit,
        ),
      );
      if (result != null && context.mounted) {
        if (!release && result.cents > (data.value?.available ?? 0)) {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l.uxExtra),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l.dialogDeleteCancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l.planDeposit),
                ),
              ],
            ),
          );
          if (ok != true) return;
        }
        await write((store) async {
          await store.contribute(
            goal.id,
            release ? -result.cents : result.cents,
          );
          if (context.mounted &&
              !release &&
              goal.saved + result.cents == goal.target) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(
                        milliseconds: MediaQuery.disableAnimationsOf(context)
                            ? 0
                            : 550,
                      ),
                      curve: Curves.elasticOut,
                      builder: (_, scale, _) => Transform.scale(
                        scale: scale,
                        child: const Icon(
                          Icons.emoji_events,
                          color: Colors.amber,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(l.uxFinish)),
                  ],
                ),
              ),
            );
          }
        });
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(goalsFirst ? l.planGoals : wallet.name)),
      body: SafeArea(
        child: data.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(planProvider(account)),
              child: Text(l.startupErrorRetry),
            ),
          ),
          data: (plan) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (goalsFirst)
                Text(
                  wallet.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              Text(
                plan.available < 0 ? l.uxShort : l.planFree,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '≈ ${money(plan.available.abs())}',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              if (plan.available > 0)
                Text('${l.planDaily} ≈ ${money(plan.daily)}'),
              ExpansionTile(
                title: Text(l.uxHow),
                children: [
                  ListTile(
                    title: Text(l.totalSum),
                    trailing: Text(money(plan.balance)),
                  ),
                  for (final p in plan.payments)
                    ListTile(
                      title: Text(p.name.isEmpty ? l.recurringTitle : p.name),
                      subtitle: Text(dates.formatMediumDate(p.date)),
                      trailing: Text(money(-p.cents)),
                    ),
                  for (final g in plan.goals)
                    if (g.saved > 0)
                      ListTile(
                        leading: const Icon(Icons.savings_outlined),
                        title: Text(g.name),
                        trailing: Text(money(-g.saved)),
                      ),
                  Text(
                    l.planNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l.uxCreate),
                onPressed: () async {
                  final result = await showDialog<_Input>(
                    context: context,
                    builder: (_) => _GoalDialog(wallet, l.uxCreate),
                  );
                  if (result != null) {
                    await write((store) async {
                      await store.create(
                        wallet.id,
                        result.name,
                        result.cents,
                        result.due,
                        result.style,
                      );
                    });
                  }
                },
              ),
              if (plan.goals.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(l.uxGoalsEmpty),
                ),
              for (final completed in [false, true])
                if (plan.goals.any((g) => (g.saved == g.target) == completed))
                  ExpansionTile(
                    key: ValueKey(completed),
                    initiallyExpanded: !completed,
                    title: Text(
                      completed ? l.shoppingListsArchiveTab : l.planGoals,
                    ),
                    children: [
                      for (final g in plan.goals.where(
                        (g) => (g.saved == g.target) == completed,
                      ))
                        Card(
                          key: ValueKey(g.id),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      _icons[g.style % 8],
                                      color: _colors[g.style ~/ 8 % 8],
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        g.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: l.shoppingListEditAction,
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () async {
                                        final input = await showDialog<_Input>(
                                          context: context,
                                          builder: (_) => _GoalDialog(
                                            wallet,
                                            l.shoppingListEditAction,
                                            goal: g,
                                          ),
                                        );
                                        if (input != null) {
                                          await write(
                                            (store) => store.edit(
                                              g.id,
                                              input.name,
                                              input.cents,
                                              input.due,
                                              input.style,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    IconButton(
                                      tooltip: l.dialogDeleteDelete,
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () async {
                                        final yes = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: Text(g.name),
                                            content: Text(l.planRemove),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx),
                                                child: Text(
                                                  l.dialogDeleteCancel,
                                                ),
                                              ),
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx, true),
                                                child: Text(
                                                  l.dialogDeleteDelete,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (yes == true) {
                                          await write((store) async {
                                            await store.delete(g.id);
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                LinearProgressIndicator(
                                  value: g.saved / g.target,
                                  color: _colors[g.style ~/ 8 % 8],
                                ),
                                const SizedBox(height: 8),
                                Text('${money(g.saved)} / ${money(g.target)}'),
                                if (completed)
                                  Text(l.uxFinish)
                                else
                                  Text(
                                    '${l.planLeft} · ${money(g.target - g.saved)}',
                                  ),
                                if (g.due != null)
                                  Text(
                                    '${l.planDue} · ${dates.formatMediumDate(g.due!)}',
                                  ),
                                if (g.due != null && g.saved < g.target)
                                  Text(
                                    '${l.tranRepeatMonthly} ≈ ${money(g.installment(plan.today))}',
                                  ),
                                Wrap(
                                  children: [
                                    if (g.saved < g.target)
                                      TextButton(
                                        onPressed: () => adjust(g, false),
                                        child: Text(l.planDeposit),
                                      ),
                                    if (g.saved > 0)
                                      TextButton(
                                        onPressed: () => adjust(g, true),
                                        child: Text(l.planRelease),
                                      ),
                                  ],
                                ),
                                if (g.entries.isNotEmpty)
                                  ExpansionTile(
                                    key: ValueKey(g.id),
                                    title: Text(l.loanHistoryTab),
                                    children: [
                                      for (final e in g.entries)
                                        ListTile(
                                          title: Text(
                                            dates.formatMediumDate(e.date),
                                          ),
                                          trailing: Text(money(e.cents)),
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _Input = ({String name, int cents, DateTime? due, int style});

class _GoalDialog extends StatefulWidget {
  const _GoalDialog(this.wallet, this.title, {this.limit, this.goal});
  final Wallet wallet;
  final String title;
  final int? limit;
  final Goal? goal;
  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  final amount = NumberEditingController();
  final name = TextEditingController();
  DateTime? due;
  int icon = 0, color = 0;
  @override
  void initState() {
    super.initState();
    final g = widget.goal;
    if (g == null) return;
    name.text = g.name;
    amount.number = g.target / 100;
    due = g.due;
    icon = g.style % 8;
    color = g.style ~/ 8 % 8;
  }

  @override
  void dispose() {
    amount.dispose();
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final creating = widget.limit == null;
    final n = amount.number * 100;
    final cents = n.isFinite ? n.round() : 0;
    final valid =
        cents > 0 &&
        cents >= (widget.goal?.saved ?? 0) &&
        cents <= (widget.limit ?? 99999999999999) &&
        (!creating || name.text.trim().isNotEmpty);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (creating)
            TextField(
              controller: name,
              maxLength: 60,
              decoration: InputDecoration(labelText: l.loanFieldName),
              onChanged: (_) => setState(() {}),
            ),
          if (!creating) ...[
            Text('${l.uxLimit} · ${_money(widget.limit!, widget.wallet)}'),
            Wrap(
              spacing: 6,
              children: [
                for (final pct in [25, 50, 100])
                  ActionChip(
                    label: Text('$pct%'),
                    onPressed: () => setState(
                      () => amount.number =
                          (widget.limit! * pct / 100).ceil() / 100,
                    ),
                  ),
              ],
            ),
          ],
          NumberField(
            controller: amount,
            autofocus: !creating,
            labelText: creating ? l.planTarget : l.transferAmount,
            suffixText: widget.wallet.currency?.symbol,
            errorText: cents < (widget.goal?.saved ?? 0)
                ? '≥ ${_money(widget.goal!.saved, widget.wallet)}'
                : widget.limit != null && cents > widget.limit!
                ? '${l.uxOver} ${_money(cents - widget.limit!, widget.wallet)}'
                : null,
            onChanged: (_) => setState(() {}),
          ),
          if (creating) ...[
            Wrap(
              children: [
                for (var i = 0; i < 8; i++)
                  IconButton(
                    isSelected: i == icon,
                    onPressed: () => setState(() => icon = i),
                    icon: Icon(
                      _icons[i],
                      color: i == icon ? _colors[color] : null,
                    ),
                  ),
              ],
            ),
            Wrap(
              children: [
                for (var i = 0; i < 8; i++)
                  IconButton(
                    onPressed: () => setState(() => color = i),
                    icon: Icon(
                      i == color ? Icons.check_circle : Icons.circle_outlined,
                      color: _colors[i],
                    ),
                  ),
              ],
            ),
            if (due != null)
              TextButton(
                onPressed: () => setState(() => due = null),
                child: Text(l.budgetClear),
              ),
            TextButton.icon(
              icon: const Icon(Icons.event_outlined),
              label: Text(
                due == null
                    ? l.planDue
                    : MaterialLocalizations.of(context).formatMediumDate(due!),
              ),
              onPressed: () async {
                final now = DateTime.now();
                final date = await showDatePicker(
                  context: context,
                  initialDate: due ?? now,
                  firstDate: due != null && due!.isBefore(now) ? due! : now,
                  lastDate: DateTime(now.year + 100),
                );
                if (mounted && date != null) setState(() => due = date);
              },
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.dialogDeleteCancel),
        ),
        FilledButton(
          onPressed: valid
              ? () => Navigator.pop(context, (
                  name: name.text.trim(),
                  cents: cents,
                  due: due,
                  style: icon + color * 8,
                ))
              : null,
          child: Text(l.settingTranSave),
        ),
      ],
    );
  }
}
