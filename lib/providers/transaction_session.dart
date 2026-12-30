import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';

// Session-only drafts never leave the provider scope or enter plaintext preferences.
typedef Draft = ({
  Transaction tx,
  String expression,
  RecurringFrequency? frequency,
});
final draftsProvider = Provider((ref) => <(int, TransactionType), Draft>{});

class RecentSave extends Notifier<int?> {
  Timer? _timer;
  @override
  int? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void mark(int id) {
    state = id;
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), () {
      if (ref.mounted && state == id) state = null;
    });
  }
}

final highlightProvider = NotifierProvider<RecentSave, int?>(RecentSave.new);
