class CsvImportRow {
  const CsvImportRow({
    required this.date,
    required this.walletName,
    required this.currencyCode,
    required this.isIncome,
    required this.categoryName,
    required this.subcategoryName,
    required this.amount,
    required this.description,
  });

  final DateTime date;
  final String walletName;
  final String currencyCode;
  final bool isIncome;
  final String categoryName;
  final String subcategoryName;
  final double amount;
  final String description;
}

class CsvImportPreview {
  const CsvImportPreview({
    required this.rows,
    required this.skippedCount,
    required this.newWalletNames,
  });

  final List<CsvImportRow> rows;
  final int skippedCount;
  final Set<String> newWalletNames;
}

abstract final class CsvImportParser {
  /// Parses an RFC-4180 CSV string into rows of fields.
  static List<List<String>> parseCsvRows(String content) {
    final cleaned = content.startsWith('\uFEFF')
        ? content.substring(1)
        : content;
    final rows = <List<String>>[];
    var currentRow = <String>[];
    final field = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < cleaned.length; i++) {
      final ch = cleaned[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < cleaned.length && cleaned[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          field.write(ch);
        }
      } else {
        if (ch == '"' && field.isEmpty) {
          inQuotes = true;
        } else if (ch == ',') {
          currentRow.add(field.toString());
          field.clear();
        } else if (ch == '\r') {
          if (i + 1 < cleaned.length && cleaned[i + 1] == '\n') {
            i++;
          }
          currentRow.add(field.toString());
          field.clear();
          if (currentRow.any((c) => c.isNotEmpty)) {
            rows.add(currentRow);
          }
          currentRow = <String>[];
        } else if (ch == '\n') {
          currentRow.add(field.toString());
          field.clear();
          if (currentRow.any((c) => c.isNotEmpty)) {
            rows.add(currentRow);
          }
          currentRow = <String>[];
        } else {
          field.write(ch);
        }
      }
    }

    if (field.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(field.toString());
      if (currentRow.any((c) => c.isNotEmpty)) {
        rows.add(currentRow);
      }
    }

    return rows;
  }

  /// Parses Pecunia-compatible CSV content into a [CsvImportPreview].
  /// Throws [FormatException] if required `Date` and `Amount` headers are missing.
  static CsvImportPreview parse(
    String csvContent, {
    required Set<String> existingWalletNames,
  }) {
    final rawRows = parseCsvRows(csvContent);
    if (rawRows.isEmpty) {
      throw const FormatException('Empty CSV file');
    }

    final headers = rawRows.first.map((h) => h.trim().toLowerCase()).toList();
    final dateIdx = headers.indexOf('date');
    final amountIdx = headers.indexOf('amount');
    if (dateIdx == -1 || amountIdx == -1) {
      throw const FormatException('Missing required Date or Amount column');
    }

    final walletIdx = headers.indexOf('wallet');
    final currencyIdx = headers.indexOf('currency');
    final typeIdx = headers.indexOf('type');
    final categoryIdx = headers.indexOf('category');
    final subcategoryIdx = headers.indexOf('subcategory');
    final descIdx = headers.indexOf('description');

    final existingLower = existingWalletNames
        .map((e) => e.trim().toLowerCase())
        .toSet();
    final newWallets = <String>{};
    final newWalletsLower = <String>{};
    final rows = <CsvImportRow>[];
    var skipped = 0;

    String cell(List<String> row, int idx) =>
        (idx >= 0 && idx < row.length) ? row[idx].trim() : '';

    for (var i = 1; i < rawRows.length; i++) {
      final raw = rawRows[i];
      final dateStr = cell(raw, dateIdx);
      final amountStr = cell(
        raw,
        amountIdx,
      ).replaceAll(RegExp(r'[\s\u00A0]+'), '');

      final date = DateTime.tryParse(dateStr);
      final parsedAmount = _parseAmount(amountStr);
      if (date == null ||
          parsedAmount == null ||
          !parsedAmount.isFinite ||
          parsedAmount == 0) {
        skipped++;
        continue;
      }

      final typeStr = cell(raw, typeIdx).toLowerCase();
      final bool isIncome;
      if (typeStr == 'income') {
        isIncome = true;
      } else if (typeStr == 'expense') {
        isIncome = false;
      } else {
        isIncome = parsedAmount > 0;
      }

      final normalizedAmount = isIncome
          ? parsedAmount.abs()
          : -parsedAmount.abs();
      final walletName = cell(raw, walletIdx);
      if (walletName.isNotEmpty) {
        final lower = walletName.toLowerCase();
        if (!existingLower.contains(lower) &&
            !newWalletsLower.contains(lower)) {
          newWalletsLower.add(lower);
          newWallets.add(walletName);
        }
      }

      rows.add(
        CsvImportRow(
          date: date,
          walletName: walletName,
          currencyCode: cell(raw, currencyIdx).toUpperCase(),
          isIncome: isIncome,
          categoryName: cell(raw, categoryIdx),
          subcategoryName: cell(raw, subcategoryIdx),
          amount: normalizedAmount,
          description: cell(raw, descIdx),
        ),
      );
    }

    return CsvImportPreview(
      rows: rows,
      skippedCount: skipped,
      newWalletNames: newWallets,
    );
  }

  static final RegExp _commaThousandsRe = RegExp(r'^[+-]?\d{1,3}(,\d{3})+$');
  static final RegExp _dotThousandsRe = RegExp(r'^[+-]?\d{1,3}(\.\d{3})+$');

  static double? _parseAmount(String raw) {
    if (raw.isEmpty) return null;
    final hasComma = raw.contains(',');
    final hasDot = raw.contains('.');

    String normalized;
    if (hasComma && hasDot) {
      final lastComma = raw.lastIndexOf(',');
      final lastDot = raw.lastIndexOf('.');
      if (lastComma > lastDot) {
        // e.g. 1.234,56 -> 1234.56
        normalized = raw.replaceAll('.', '').replaceAll(',', '.');
      } else {
        // e.g. 1,234.56 -> 1234.56
        normalized = raw.replaceAll(',', '');
      }
    } else if (hasComma) {
      if (_commaThousandsRe.hasMatch(raw)) {
        normalized = raw.replaceAll(',', '');
      } else if (raw.indexOf(',') == raw.lastIndexOf(',')) {
        normalized = raw.replaceAll(',', '.');
      } else {
        return null;
      }
    } else if (hasDot) {
      final firstDot = raw.indexOf('.');
      final lastDot = raw.lastIndexOf('.');
      if (firstDot != lastDot) {
        if (_dotThousandsRe.hasMatch(raw)) {
          normalized = raw.replaceAll('.', '');
        } else {
          return null;
        }
      } else {
        normalized = raw;
      }
    } else {
      normalized = raw;
    }

    final parsed = double.tryParse(normalized);
    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }
}
