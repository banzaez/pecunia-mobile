import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/models/shopping_item_unit.dart';
import 'package:pecunia/models/shopping_list_item.dart';
import 'package:pecunia/util/shopping_input.dart';

void main() {
  final input = ShoppingInput();
  test(
    'parses units, numbers, bullets and preserves ambiguous names on request',
    () {
      final rows = input.lines(
        '• Молоко 2 шт 45\n2) Картошка 2,5 кг 32\n- Хлеб 28\nВода 6 шт\nБананы\nСыр 0.125кг 300',
        1,
      );
      expect(rows.map((i) => i.name), [
        'Молоко',
        'Картошка',
        'Хлеб',
        'Вода',
        'Бананы',
        'Сыр',
      ]);
      expect(rows.map((i) => i.lineTotal), [90, 80, 28, 0, 0, 37.5]);
      expect(rows[3].quantity, 6);
      expect(rows[1].unit, ShoppingItemUnit.kg);
      expect(input.parse('iPhone 16', 1, literal: true).name, 'iPhone 16');
      expect(input.parse('Coffee 0 kg', 1).name, 'Coffee 0 kg');
      expect(departmentOf(rows.first), Department.dairy);
    },
  );
  test('receipt skips totals and tax', () {
    final rows = input.lines(
      ShoppingInput.receipt('Milk 45.00\nХлеб 28,00 А\nПДВ 2,00\nИтого 73,00'),
      1,
    );
    expect(rows.map((i) => i.price), [45, 28]);
  });
  test(
    'receipt parses unicode scripts, currencies and multilingual totals',
    () {
      final parsed = ShoppingInput.receipt(
        'Käse 4,50 €\n'
        'Żurek 12.90 zł\n'
        'Kahve 85.00 ₺\n'
        'りんご 150 ¥\n'
        '우유 2 500 ₩\n'
        '苹果 12.50 *\n'
        'خبز 5 €\n'
        'Касса 1\n'
        'Milk 2 pcs\n'
        'MwSt 0,70\n'
        'Suma 17,40\n'
        'Toplam 85,00\n'
        '合計 150\n'
        '합계 2500\n'
        '合计 12.50\n'
        'المجموع 5',
      );
      final rows = input.lines(parsed, 1);
      expect(rows.map((i) => i.name), [
        'Käse',
        'Żurek',
        'Kahve',
        'りんご',
        '우유',
        '苹果',
        'خبز',
      ]);
      expect(rows.map((i) => i.price), [4.5, 12.9, 85, 150, 2500, 12.5, 5]);
    },
  );
  test(
    'price history respects currency, quantity unit and purchase status',
    () {
      const i = ShoppingListItem(
        listId: 1,
        name: 'Milk',
        isChecked: true,
        price: 10,
        actualPrice: 12,
        unit: ShoppingItemUnit.l,
      );
      final h = ShoppingHistory([
        {...i.toMap(), 'currency': 'UAH', 'pinned': 1},
      ], 'UAH');
      expect(h.suggestions('mi').single.price, 12);
      expect(h.suggestions('mi').single.estimated, isTrue);
      h.updateRows([
        {
          ...i.toMap(),
          'currency': 'UAH',
          'name': 'Cream',
          'actual_price': 15.0,
          'pinned': 1,
        },
      ]);
      expect(h.suggestions('mi'), isEmpty);
      expect(h.suggestions('cre').single.price, 15);
      expect(h.pins.containsKey('cream'), isTrue);
      expect(
        h.refresh(const ShoppingListItem(listId: 2, name: 'Milk')).price,
        isNull,
      );
      expect(
        ShoppingHistory([
          {...i.toMap(), 'currency': 'EUR'},
        ], 'UAH').suggestions('').single.price,
        isNull,
      );
    },
  );
  test(
    'bulk merges compatible lines and matches receipt totals to the plan',
    () {
      const planned = ShoppingListItem(
        id: 1,
        listId: 3,
        name: 'Milk',
        price: 19,
        quantity: 2,
      );
      final batch = ShoppingBatch([
        planned,
      ], input.lines('milk 3 pcs\nBread 1 kg\nBread 2 kg\nMilk 2 l', 3));
      expect(batch.items.map((i) => i.quantity), [5, 3, 2]);
      expect(batch.matches.length, 2);
      final receipt = input.lines(
        ShoppingInput.receipt('Milk 2 pcs 46.00\nTOTAL 46.00'),
        3,
        receipt: true,
      );
      final bought = ShoppingBatch([planned], receipt).items.single;
      expect(bought.id, 1);
      expect(bought.isChecked, isTrue);
      expect(bought.actualPrice, 23);
      expect(bought.price, 19);
      expect(bought.lineTotal, 46);
    },
  );
}
