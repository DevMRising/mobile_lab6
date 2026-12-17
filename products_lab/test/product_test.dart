import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:products_lab/data/favorites_store.dart';
import 'package:products_lab/data/product_api_client.dart';
import 'package:products_lab/data/product_repository.dart';
import 'package:products_lab/screens/product_list_screen.dart';
import 'package:products_lab/state/product_state.dart';
import 'package:products_lab/widgets/product_image.dart';

Map<String, dynamic> item(int id, String title, num price, num rating) => {
  'id': id,
  'title': title,
  'category': 'groceries',
  'price': price,
  'rating': rating,
  'description': 'Description of $title',
  'stock': 9,
  'thumbnail': 'https://example.com/image.png',
  'images': [],
};

final sample = [
  item(16, 'Apple', 1.99, 4.5),
  item(17, 'Beef Steak', 12.99, 4.9),
  item(19, 'Chicken Meat', 9.99, 4.2),
  item(21, 'Cucumber', 1.49, 3.8),
  item(23, 'Eggs', 2.99, 4.0),
  item(28, 'Ice Cream', 5.49, 4.1),
  item(30, 'Kiwi', 2.49, 4.4),
  item(32, 'Milk', 3.49, 4.3),
  item(35, 'Potatoes', 2.29, 4.2),
  item(38, 'Rice', 5.99, 4.5),
  item(18, 'Cat Food', 8.99, 4.1),
];

Future<ProductState> makeState({
  int status = 200,
  List<Map<String, dynamic>>? data,
}) async {
  final prefs = await SharedPreferences.getInstance();
  final client = MockClient((request) async {
    expect(request.url.path, '/products/category/groceries');
    expect(request.url.queryParameters['limit'], '0');
    return http.Response(jsonEncode({'products': data ?? sample}), status);
  });
  return ProductState(
    ProductRepository(ProductApiClient(client)),
    FavoritesStore(prefs),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'Ten supermarket products, five categories, non-food excluded',
    () async {
      final state = await makeState();
      await state.load();
      expect(state.visibleProducts.length, 10);
      for (final product in state.visibleProducts) {
        expect(product.description, matches(RegExp(r'[А-Яа-яЁё]')));
        expect(product.description, isNot(contains('Description of')));
      }
      expect(state.categories, [
        'Молочные продукты',
        'Мясо',
        'Овощи',
        'Прочее',
        'Фрукты',
      ]);
      for (final category in state.categories) {
        state.filter(category);
        expect(state.visibleProducts.length, 2);
      }
      state.filter(null);
      expect(state.visibleProducts.any((product) => product.id == 18), isFalse);
      expect(state.visibleProducts.first.formattedPrice, r'$12.99');
      state.dispose();
    },
  );

  test('Russian search ignores case and spaces; empty result', () async {
    final state = await makeState();
    await state.load();
    state.search('  ЯБЛ ');
    expect(state.visibleProducts.single.title, 'Яблоко');
    state.search('неизвестно');
    expect(state.visibleProducts, isEmpty);
    state.dispose();
  });

  test('Search and category filter combine', () async {
    final state = await makeState();
    await state.load();
    state.filter('Овощи');
    expect(state.visibleProducts.length, 2);
    state.search('молоко');
    expect(state.visibleProducts, isEmpty);
    state.filter(null);
    expect(state.visibleProducts.single.title, 'Молоко');
    state.dispose();
  });

  test('Price filter includes both bounds and combines with other filters', () async {
    final state = await makeState();
    await state.load();
    expect(state.priceCeiling, 13);
    state.setPriceRange((min: 1.99, max: 2.49));
    expect(state.visibleProducts.map((p) => p.id).toSet(), {16, 30, 35});
    state.filter('Фрукты');
    expect(state.visibleProducts.length, 2);
    state.search('киви');
    expect(state.visibleProducts.single.id, 30);
    state.setPriceRange((min: 3, max: 5));
    expect(state.visibleProducts, isEmpty);
    state.setPriceRange(null);
    expect(state.visibleProducts.single.id, 30);
    expect(
      () => state.setPriceRange((min: 5, max: 2)),
      throwsArgumentError,
    );
    state.dispose();
  });

  testWidgets('Price range dialog applies and clears filter', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = await makeState();
    await state.load();
    await tester.pumpWidget(MaterialApp(home: ProductListScreen(state: state)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Цена'));
    await tester.pumpAndSettle();

    final slider = tester.widget<RangeSlider>(find.byType(RangeSlider));
    slider.onChanged!(const RangeValues(2, 4));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Применить'));
    await tester.pumpAndSettle();
    expect(state.visibleProducts.map((p) => p.id).toSet(), {30, 35, 23, 32});
    expect(find.text('Найдено: 4'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Сбросить диапазон цен'));
    await tester.pumpAndSettle();
    expect(state.visibleProducts.length, 10);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  test('Price ascending, descending and rating', () async {
    final state = await makeState();
    await state.load();
    state.changeSort(ProductSort.priceAscending);
    expect(state.visibleProducts.first.id, 21);
    state.changeSort(ProductSort.priceDescending);
    expect(state.visibleProducts.first.id, 17);
    state.changeSort(ProductSort.rating);
    expect(state.visibleProducts.first.id, 17);
    state.dispose();
  });

  test('Favorites survive state recreation and can be removed', () async {
    final state = await makeState();
    await state.load();
    await state.toggleFavorite(16);
    state.toggleFavoritesOnly();
    expect(state.visibleProducts.single.id, 16);
    state.dispose();
    final restored = await makeState();
    await restored.load();
    expect(restored.isFavorite(16), isTrue);
    await restored.toggleFavorite(16);
    expect(restored.isFavorite(16), isFalse);
    restored.dispose();
  });

  test('HTTP error ends loading and shows error state', () async {
    final state = await makeState(status: 503);
    final future = state.load();
    expect(state.loading, isTrue);
    await future;
    expect(state.loading, isFalse);
    expect(state.error, isNotNull);
    state.dispose();
  });

  test('Missing product does not cause crash; only one image', () async {
    final state = await makeState(
      data: sample.where((p) => p['id'] != 17).toList(),
    );
    await state.load();
    expect(state.visibleProducts.length, 9);
    expect(
      state.visibleProducts.where((p) => state.showsImage(p.id)).length,
      1,
    );
    state.dispose();
  });

  testWidgets('Compact screen: only beef has image; details open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = await makeState();
    await state.load();
    await tester.pumpWidget(MaterialApp(home: ProductListScreen(state: state)));
    await tester.pumpAndSettle();
    expect(find.byType(ProductImage), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'молоко');
    await tester.pumpAndSettle();
    expect(find.byType(ProductImage), findsNothing);
    await tester.tap(find.text('Молоко'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Свежее питательное молоко, подходящее для ежедневного употребления и приготовления различных блюд.',
      ),
      findsOneWidget,
    );
    expect(find.byType(ProductImage), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'говядина');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Говядина'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Качественный говяжий стейк, подходящий для приготовления на гриле или жарки до желаемой степени прожарки.',
      ),
      findsOneWidget,
    );
    expect(find.byType(ProductImage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
}
