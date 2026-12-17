import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/product_state.dart';
import '../widgets/product_card.dart';
import '../widgets/price_filter.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, required this.state});
  final ProductState state;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _search = TextEditingController();
  ProductState get state => widget.state;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) {
      final products = state.visibleProducts;
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Справочник продуктов',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              tooltip: state.favoritesOnly ? 'Все продукты' : 'Избранное',
              icon: Icon(
                state.favoritesOnly ? Icons.favorite : Icons.favorite_border,
              ),
              onPressed: state.toggleFavoritesOnly,
            ),
            IconButton(
              tooltip: 'Обновить',
              onPressed: state.loading ? null : state.load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _search,
                      onChanged: state.search,
                      decoration: InputDecoration(
                        hintText: 'Поиск по названию',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Очистить',
                                onPressed: () {
                                  _search.clear();
                                  state.search('');
                                },
                                icon: const Icon(Icons.clear),
                              ),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Все'),
                            selected: state.category == null,
                            onSelected: (_) => state.filter(null),
                          ),
                          for (final category in state.categories)
                            Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: ChoiceChip(
                                label: Text(category.replaceAll('-', ' ')),
                                selected: state.category == category,
                                onSelected: (selected) =>
                                    state.filter(selected ? category : null),
                              ),
                            ),
                        ],
                      ),
                    ),
                    PriceFilter(state: state),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          state.favoritesOnly
                              ? 'Избранное: ${products.length}'
                              : 'Найдено: ${products.length}',
                        ),
                        PopupMenuButton<ProductSort>(
                          tooltip: 'Сортировка',
                          initialValue: state.sort,
                          onSelected: state.changeSort,
                          itemBuilder: (_) => [
                            for (final sort in ProductSort.values)
                              PopupMenuItem(
                                value: sort,
                                child: Text(sort.label),
                              ),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.sort, size: 20),
                                const SizedBox(width: 6),
                                Text(state.sort.label),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Expanded(child: _buildContent(products)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _buildContent(List<Product> products) {
    if (state.loading) return const Center(child: CircularProgressIndicator());
    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 44),
            const SizedBox(height: 12),
            Text(state.error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: state.load, child: const Text('Повторить')),
          ],
        ),
      );
    }
    if (products.isEmpty) {
      return Center(
        child: Text(
          state.favoritesOnly
              ? 'Нет подходящих избранных продуктов'
              : 'Продукты не найдены',
          textAlign: TextAlign.center,
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: state.load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            state: state,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ProductDetailScreen(product: product, state: state),
              ),
            ),
          );
        },
      ),
    );
  }
}
