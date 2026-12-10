import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/widgets/transfer/transfer.dart';

class SettingTransaction extends StatelessWidget {
  const SettingTransaction({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () => setting(context, TransactionType.expense),
              child: Text(l10n.homeButtonExpense),
            ),
          ),
          AppSpaces.h8,
          const Transfer(),
          AppSpaces.h8,
          Expanded(
            child: ElevatedButton(
              onPressed: () => setting(context, TransactionType.income),
              child: Text(l10n.homeButtonIncome),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> setting(
    BuildContext context,
    TransactionType type, [
    Transaction? transaction,
  ]) async {
    await context.push<bool>(
      AppRoute.transactionForm.path,
      extra: TransactionFormArguments(type: type, transaction: transaction),
    );
  }
}
