import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';

String presetPayload(Transaction tx) => jsonEncode({
  'category_id': tx.category!.id,
  'subcategory_id': tx.subcategory?.id,
  'amount': tx.amount,
  'description': tx.description,
});

final pinnedProvider = FutureProvider.autoDispose
    .family<List<Transaction>, int>((ref, id) async {
      final categoryState = ref.watch(categoryNotifierProvider);
      final db = ref.watch(sqlProviderProvider).database;
      final rows = await db.query(
        'pinned_presets',
        where: 'wallet_id=?',
        whereArgs: [id],
        orderBy: 'rowid DESC',
      );
      return [
        for (final row in rows)
          () {
            final data =
                jsonDecode(row['payload'] as String) as Map<String, dynamic>;
            final tx = Transaction.fromJson({
              ...data,
              'wallet_id': id,
              'created_at': DateTime.now().toIso8601String(),
            });
            final catId = data['category_id'] as int?;
            final subId = data['subcategory_id'] as int?;
            return tx.copyWith(
              category:
                  tx.category ??
                  (catId != null ? categoryState.findById(catId) : null),
              subcategory:
                  tx.subcategory ??
                  (subId != null ? categoryState.findById(subId) : null),
            );
          }(),
      ];
    });

Future<void> togglePin(WidgetRef ref, Transaction tx, bool pinned) async {
  final db = ref.read(sqlProviderProvider).database;
  final payload = presetPayload(tx);
  if (pinned) {
    await db.delete(
      'pinned_presets',
      where: 'wallet_id=? AND payload=?',
      whereArgs: [tx.walletId, payload],
    );
  } else {
    await db.rawInsert(
      'INSERT OR IGNORE INTO pinned_presets(wallet_id,payload) VALUES(?,?)',
      [tx.walletId, payload],
    );
  }
  if (ref.context.mounted) ref.invalidate(pinnedProvider(tx.walletId));
}
