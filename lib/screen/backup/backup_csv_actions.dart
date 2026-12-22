part of 'backup_controller.dart';

String _csvEscape(String raw) {
  final trimmedLeft = raw.trimLeft();
  final needsFormulaPrefix =
      trimmedLeft.isNotEmpty &&
      const ['=', '+', '-', '@', '\t', '\r'].contains(trimmedLeft[0]);
  final neutralized = needsFormulaPrefix ? "'$raw" : raw;
  final escaped = neutralized.replaceAll('"', '""');
  return '"$escaped"';
}

Future<Uint8List> _buildTransactionsCsvBytes(
  SQLProvider sql,
  AppLocalizations l10n,
) async {
  final transactions = await sql.transactions.selectAll();
  final wallets = await sql.wallets.selectAll();
  final walletMap = {for (final w in wallets) w.id: w};

  final buffer = StringBuffer('\uFEFF');
  buffer.writeln(
    'Date,Wallet,Currency,Type,Category,Subcategory,Amount,Description',
  );

  for (final t in transactions) {
    final wallet = walletMap[t.walletId];
    final walletName = wallet?.name ?? '';
    final currency = wallet?.currency?.code ?? '';
    final type = t.amount >= 0 ? 'income' : 'expense';
    final cat = t.category?.localizedName(l10n) ?? '';
    final sub = t.subcategory?.localizedName(l10n) ?? '';
    buffer.writeln(
      [
        _csvEscape(t.createdAt.toIso8601String()),
        _csvEscape(walletName),
        _csvEscape(currency),
        _csvEscape(type),
        _csvEscape(cat),
        _csvEscape(sub),
        t.amount.toStringAsFixed(2),
        _csvEscape(t.description),
      ].join(','),
    );
  }

  return Uint8List.fromList(utf8.encode(buffer.toString()));
}

Future<int> _importCsvRowsIntoDb({
  required SQLProvider sql,
  required CsvImportPreview preview,
  required AppLocalizations l10n,
  required Currency? defaultCurrency,
  required List<FinanceCategory> allIncome,
  required List<FinanceCategory> allExpense,
}) async {
  final existingWallets = await sql.wallets.selectAll();
  final walletByLower = <String, Wallet>{
    for (final w in existingWallets) w.name.trim().toLowerCase(): w,
  };
  final fallbackWallet = existingWallets.isNotEmpty
      ? existingWallets.first
      : null;
  const currencyService = CurrencyService();

  FinanceCategory matchCategory(String name, bool isIncome) {
    final pool = isIncome ? allIncome : allExpense;
    final lower = name.trim().toLowerCase();
    if (lower.isEmpty) {
      return isIncome
          ? FinanceCategories.otherIncome
          : FinanceCategories.otherExpenses;
    }
    for (final cat in pool) {
      if (cat.localizedName(l10n).toLowerCase() == lower) {
        return cat;
      }
    }
    return isIncome
        ? FinanceCategories.otherIncome
        : FinanceCategories.otherExpenses;
  }

  FinanceCategory? matchSubcategory(FinanceCategory parent, String subName) {
    final lower = subName.trim().toLowerCase();
    if (lower.isEmpty) return null;
    for (final sub in parent.subcategories) {
      if (sub.localizedName(l10n).toLowerCase() == lower) {
        return sub;
      }
    }
    return null;
  }

  var importedCount = 0;
  await sql.database.transaction((txn) async {
    final transactions = <Transaction>[];
    for (final row in preview.rows) {
      Wallet? wallet;
      if (row.walletName.isNotEmpty) {
        final key = row.walletName.trim().toLowerCase();
        wallet = walletByLower[key];
        if (wallet == null) {
          final currency =
              currencyService.findByCode(row.currencyCode) ?? defaultCurrency;
          final newWallet = Wallet(
            name: row.walletName,
            currency: currency,
            description: '',
            showBalance: true,
            isRoundUp: false,
          );
          final newId = await txn.insert(
            SQLTableWallets.tableName,
            newWallet.toJson()..remove(SQLTableWallets.columnId),
          );
          wallet = Wallet(
            id: newId,
            name: newWallet.name,
            currency: newWallet.currency,
            description: newWallet.description,
            showBalance: newWallet.showBalance,
            isRoundUp: newWallet.isRoundUp,
          );
          walletByLower[key] = wallet;
        }
      } else {
        wallet = fallbackWallet;
      }

      if (wallet == null) continue;

      final cat = matchCategory(row.categoryName, row.isIncome);
      final sub = matchSubcategory(cat, row.subcategoryName);

      transactions.add(
        Transaction(
          id: 0,
          walletId: wallet.id,
          amount: row.amount,
          category: cat,
          subcategory: sub,
          description: row.description,
          createdAt: row.date,
        ),
      );
    }

    if (transactions.isNotEmpty) {
      final batch = txn.batch();
      for (final tx in transactions) {
        batch.insert(
          SQLTableTransactions.tableName,
          tx.toJson()..remove(SQLTableTransactions.columnId),
        );
      }
      await batch.commit(noResult: true);
    }
    importedCount = transactions.length;
  });

  return importedCount;
}
