import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/currency/currency_catalog.dart';
import 'package:pigeon_planet/core/currency/currency_state.dart';
import 'package:pigeon_planet/features/market/model/product_model.dart';

void main() {
  test('currency state starts unresolved instead of assuming EGP', () {
    const state = CurrencyState();

    expect(state.hasCurrency, isFalse);
    expect(() => state.convert(100), throwsStateError);
  });

  test('unknown currency codes are rejected instead of formatted as EGP', () {
    expect(() => CurrencyCatalog.of(''), throwsArgumentError);
    expect(() => CurrencyCatalog.of('XXX'), throwsArgumentError);
  });

  test('priced API models require an explicit currency', () {
    expect(
      () => ProductModel.fromJson({
        'id': 1,
        'title': 'Product',
        'description': '',
        'price': '10.00',
      }, 'supplies'),
      throwsA(isA<TypeError>()),
    );

    final product = ProductModel.fromJson({
      'id': 1,
      'title': 'Product',
      'description': '',
      'price': '10.00',
      'currency': 'KWD',
    }, 'supplies');
    expect(product.currency, 'KWD');
  });
}
