import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/util/csv_import_parser.dart';

void main() {
  test('CsvImportParser parses UTF-8 BOM, quoted commas, escaped quotes, and new wallets', () {
    const csv =
        '\uFEFFDate,Wallet,Currency,Type,Category,Subcategory,Amount,Description\r\n'
        '2026-03-01T10:00:00,"Main Card",USD,expense,"Food & Drinks",Coffee,-4.50,"Latte, ""oat milk"""\r\n'
        '2026-03-02T12:00:00,"Cash EUR",EUR,income,Salary,,2000.00,Monthly pay\r\n'
        'bad-date,Main Card,USD,expense,Other,,10.00,Invalid row\r\n'
        '2026-03-03T12:00:00,Main Card,USD,expense,Other,,0,Zero amount\r\n';

    final preview = CsvImportParser.parse(
      csv,
      existingWalletNames: {'main card'},
    );

    expect(preview.rows, hasLength(2));
    expect(preview.skippedCount, 2);
    expect(preview.newWalletNames, {'Cash EUR'});

    final first = preview.rows[0];
    expect(first.walletName, 'Main Card');
    expect(first.currencyCode, 'USD');
    expect(first.isIncome, isFalse);
    expect(first.amount, -4.50);
    expect(first.categoryName, 'Food & Drinks');
    expect(first.subcategoryName, 'Coffee');
    expect(first.description, 'Latte, "oat milk"');

    final second = preview.rows[1];
    expect(second.walletName, 'Cash EUR');
    expect(second.isIncome, isTrue);
    expect(second.amount, 2000.0);
  });

  test('CsvImportParser normalizes unsigned expense amounts to negative', () {
    const csv =
        'Date,Type,Amount\n2026-03-01,expense,25.5\n2026-03-02,income,-100\n';
    final preview = CsvImportParser.parse(csv, existingWalletNames: const {});

    expect(preview.rows, hasLength(2));
    expect(preview.rows[0].isIncome, isFalse);
    expect(preview.rows[0].amount, -25.5);
    expect(preview.rows[1].isIncome, isTrue);
    expect(preview.rows[1].amount, 100.0);
  });

  test(
    'CsvImportParser throws FormatException when required columns are missing',
    () {
      const csv = 'Wallet,Currency,Description\nCard,USD,Test\n';
      expect(
        () => CsvImportParser.parse(csv, existingWalletNames: const {}),
        throwsFormatException,
      );
    },
  );
}
