import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/widgets/transfer/transfer_controller.dart';

Wallet _wallet(int id, String code) => Wallet(
  id: id,
  name: 'Wallet $id',
  currency: Currency(code: code, name: code, symbol: code, flag: ''),
  description: '',
  showBalance: true,
  isRoundUp: false,
);

void main() {
  group('TransferController', () {
    test('isOk requires both wallets, different IDs, and positive amount', () {
      final w1 = _wallet(1, 'USD');
      final w2 = _wallet(2, 'USD');
      final ctrl = TransferController(initialFrom: w1);

      ctrl.total.text = '100';
      expect(ctrl.isOk(), isFalse);

      ctrl.to = w1;
      expect(ctrl.hasWalletError, isTrue);
      expect(ctrl.isOk(), isFalse);

      ctrl.to = w2;
      expect(ctrl.hasWalletError, isFalse);
      expect(ctrl.amount.number, 100);
      expect(ctrl.isOk(), isTrue);

      ctrl.dispose();
    });

    test('calculates total with exchange rate and division toggle', () {
      final w1 = _wallet(1, 'EUR');
      final w2 = _wallet(2, 'USD');
      final ctrl = TransferController(initialFrom: w1, initialTo: w2);

      expect(ctrl.differentCurrencies, isTrue);

      ctrl.amount.text = '100';
      ctrl.exchangeRate.text = '1.1';
      expect(ctrl.total.number, 110);

      ctrl.toggleDivisionSign();
      expect(ctrl.divisionSign, isTrue);
      // Rate is inverted to 1 / 1.1 (~0.90909) so total stays ~110
      expect(ctrl.exchangeRate.number.toDouble(), closeTo(0.90909, 0.0001));
      expect(ctrl.total.number.toDouble(), closeTo(110.0, 0.05));

      ctrl.dispose();
    });

    test('preserves tiny exchange rates without resetting to 1.0 or scientific notation', () {
      final w1 = _wallet(1, 'LBP');
      final w2 = _wallet(2, 'KWD');
      final ctrl = TransferController(
        initialFrom: w1,
        initialTo: w2,
        rateResolver: (_, _) => 0.0000034,
      );

      expect(ctrl.exchangeRate.text, '0.0000034');
      expect(ctrl.exchangeRate.number.toDouble(), closeTo(0.0000034, 1e-8));
      ctrl.dispose();
    });

    test('editing total recalculates exchangeRate in both multiply and divide modes', () {
      final w1 = _wallet(1, 'USD');
      final w2 = _wallet(2, 'EUR');
      final ctrl = TransferController(
        initialFrom: w1,
        initialTo: w2,
        rateResolver: (_, _) => 0.92,
      );

      ctrl.amount.text = '100';
      expect(ctrl.total.number, 92);

      // User edits total directly to 90 -> rate updates to 0.9
      ctrl.total.text = '90';
      expect(ctrl.exchangeRate.number.toDouble(), closeTo(0.9, 0.0001));

      // Toggling divisionSign keeps total at 90 and inverts rate to 100/90
      ctrl.toggleDivisionSign();
      expect(ctrl.total.number.toDouble(), closeTo(90.0, 0.05));
      expect(ctrl.exchangeRate.number.toDouble(), closeTo(1.11111, 0.0001));

      // Editing total in division mode updates rate = amount / total
      ctrl.total.text = '80';
      expect(ctrl.exchangeRate.number.toDouble(), closeTo(1.25, 0.0001));

      ctrl.dispose();
    });

    test('swapWallets flips source and destination wallets', () {
      final w1 = _wallet(1, 'EUR');
      final w2 = _wallet(2, 'USD');
      final ctrl = TransferController(initialFrom: w1, initialTo: w2);

      ctrl.swapWallets();
      expect(ctrl.from?.id, 2);
      expect(ctrl.to?.id, 1);

      ctrl.dispose();
    });
  });
}
