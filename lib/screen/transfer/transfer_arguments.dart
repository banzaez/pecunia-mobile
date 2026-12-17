import 'package:pecunia/models/transaction.dart';

/// Existing transfer pair to edit; both legs share a transferGroupId.
class TransferArguments {
  const TransferArguments({required this.from, required this.to});

  final Transaction from;
  final Transaction to;
}
