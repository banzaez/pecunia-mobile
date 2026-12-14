import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/providers/budget_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('BudgetNotifier persists and clears category limits', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(budgetNotifierProvider), isEmpty);

    await container.read(budgetNotifierProvider.notifier).setBudget(10, 5000);
    expect(container.read(budgetNotifierProvider)[10], 5000);

    await container.read(budgetNotifierProvider.notifier).setBudget(10, null);
    expect(container.read(budgetNotifierProvider).containsKey(10), isFalse);
  });
}
