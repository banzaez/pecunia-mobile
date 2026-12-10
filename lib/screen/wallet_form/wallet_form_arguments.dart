import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/wallet.dart';

class WalletFormArguments {
  const WalletFormArguments({
    this.wallet,
    this.defaultCurrency,
  });

  final Wallet? wallet;
  final Currency? defaultCurrency;
}
