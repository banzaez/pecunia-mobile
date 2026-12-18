import 'package:pecunia/models/transaction_type.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/sql/sql_provider.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/fields/app_search_field.dart';

class ShoppingLinkExpenseSheet extends StatefulWidget {
  const ShoppingLinkExpenseSheet({
    super.key,
    required this.sql,
    required this.walletId,
    required this.excludeListId,
    required this.currencySymbol,
    required this.roundUp,
  });

  final SQLProvider sql;
  final int walletId;
  final int excludeListId;
  final String? currencySymbol;
  final bool roundUp;

  @override
  State<ShoppingLinkExpenseSheet> createState() =>
      ShoppingLinkExpenseSheetState();
}

class ShoppingLinkExpenseSheetState extends State<ShoppingLinkExpenseSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;
  List<Transaction> _expenses = const [];
  bool _loading = true;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load(String query) async {
    final reqId = ++_requestId;
    final trimmed = query.trim();
    try {
      final results = await Future.wait<Object>([
        trimmed.isEmpty
            ? widget.sql.transactions.selectExpensesByWalletId(
                widget.walletId,
                limit: 30,
              )
            : widget.sql.transactions.searchByWalletId(
                widget.walletId,
                trimmed,
                type: TransactionType.expense,
                limit: 50,
              ),
        widget.sql.shoppingLists.selectAllLinkedTransactionIds(
          excludeListId: widget.excludeListId,
          includeLoanPayments: true,
        ),
      ]);
      if (!mounted || reqId != _requestId) return;
      final candidates = (results[0] as List<Transaction>).where(
        (t) => t.amount < 0,
      );
      final alreadyLinked = results[1] as Set<int>;
      setState(() {
        _expenses = candidates
            .where((t) => !alreadyLinked.contains(t.id))
            .toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted && reqId == _requestId) {
        setState(() => _loading = false);
      }
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _load(value));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.shoppingListLinkExistingAction,
            style: AppTextStyle.titleLg(color: AppColors.onSurface(context)),
          ),
          AppSpaces.v12,
          AppSearchField(
            controller: _searchCtrl,
            hint: l10n.shoppingListLinkSearchHint,
            autofocus: true,
            onChanged: _onQueryChanged,
          ),
          AppSpaces.v12,
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: CircularProgressIndicator(),
            )
          else if (_expenses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                _searchCtrl.text.trim().isEmpty
                    ? l10n.shoppingListNoExpensesToLink
                    : l10n.searchNothingFound,
                style: AppTextStyle.bodyMd(
                  color: AppColors.onSurfaceVariant(context),
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _expenses.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final tx = _expenses[index];
                  final catName =
                      tx.category?.localizedName(l10n) ?? l10n.tranItemExpense;
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.mdAll,
                      side: BorderSide(
                        color: AppColors.outlineVariant(context),
                      ),
                    ),
                    leading: Icon(
                      CategoryIconHelper.getCategoryIcon(tx.category),
                      color: AppColors.expenseAccent(context),
                    ),
                    title: Text(
                      tx.description.isNotEmpty ? tx.description : catName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text('$catName · ${tx.createdAt.formatDDMMYYYY}'),
                    trailing: Text(
                      tx.amount.abs().formatCurrency(
                        widget.currencySymbol,
                        roundUp: widget.roundUp,
                        sign: '−',
                      ),
                      style: AppTextStyle.monoMd(
                        color: AppColors.expenseAccent(context),
                      ),
                    ),
                    onTap: () => Navigator.of(context).pop(tx),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
