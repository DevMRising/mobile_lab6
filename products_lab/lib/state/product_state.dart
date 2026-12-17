import 'package:flutter/foundation.dart';

import '../data/favorites_store.dart';
import '../data/product_repository.dart';
import '../models/product.dart';

typedef PriceRange = ({double min, double max});

enum ProductSort {
  name('По названию'),
  priceAscending('Сначала дешевле'),
  priceDescending('Сначала дороже'),
  rating('По рейтингу');

  const ProductSort(this.label);
  final String label;
}

class ProductState extends ChangeNotifier {
  ProductState(this._repository, this._favoritesStore)
    : _favorites = _favoritesStore.read();

  final ProductRepository _repository;
  final FavoritesStore _favoritesStore;
  List<Product> _products = [];
  final Set<int> _favorites;
  String _query = '';
  String? _category;
  PriceRange? _priceRange;
  ProductSort _sort = ProductSort.name;
  bool _favoritesOnly = false;
  bool _loading = false;
  bool _disposed = false;
  String? _error;
  Future<void> _pendingSave = Future.value();

  bool get loading => _loading;
  String? get error => _error;
  String? get category => _category;
  ProductSort get sort => _sort;
  PriceRange? get priceRange => _priceRange;
  bool get hasProducts => _products.isNotEmpty;
  double get priceCeiling => _products
      .fold<double>(1, (max, product) => product.price > max ? product.price : max)
      .ceilToDouble();
  bool get favoritesOnly => _favoritesOnly;
  bool showsImage(int id) => _products.isNotEmpty && _products.first.id == id;
  bool isFavorite(int id) => _favorites.contains(id);
  List<String> get categories =>
      _products.map((p) => p.category).toSet().toList()..sort();

  List<Product> get visibleProducts {
    final range = _priceRange;
    final result = _products
        .where(
          (p) =>
              p.title.toLowerCase().contains(_query) &&
              (_category == null || p.category == _category) &&
              (range == null ||
                  (p.price >= range.min && p.price <= range.max)) &&
              (!_favoritesOnly || isFavorite(p.id)),
        )
        .toList();
    result.sort((a, b) {
      final comparison = switch (_sort) {
        ProductSort.name => a.title.toLowerCase().compareTo(
          b.title.toLowerCase(),
        ),
        ProductSort.priceAscending => a.price.compareTo(b.price),
        ProductSort.priceDescending => b.price.compareTo(a.price),
        ProductSort.rating => b.rating.compareTo(a.rating),
      };
      return comparison == 0 ? a.id.compareTo(b.id) : comparison;
    });
    return result;
  }

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final products = await _repository.getProducts();
      if (_disposed) return;
      _products = products;
      if (!categories.contains(_category)) _category = null;
    } catch (_) {
      if (!_disposed) {
        _error =
            'Не удалось загрузить каталог. Проверьте подключение к интернету.';
      }
    } finally {
      if (!_disposed) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  void search(String value) {
    _query = value.trim().toLowerCase();
    notifyListeners();
  }

  void filter(String? value) {
    _category = value;
    notifyListeners();
  }

  void setPriceRange(PriceRange? value) {
    if (value != null &&
        (!value.min.isFinite ||
            !value.max.isFinite ||
            value.min < 0 ||
            value.min > value.max)) {
      throw ArgumentError.value(value, 'value', 'Invalid price range');
    }
    _priceRange = value;
    notifyListeners();
  }

  void changeSort(ProductSort value) {
    _sort = value;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  Future<void> toggleFavorite(int id) {
    if (!_favorites.remove(id)) _favorites.add(id);
    notifyListeners();
    final snapshot = Set<int>.of(_favorites);
    final save = _pendingSave.then((_) => _favoritesStore.save(snapshot));
    _pendingSave = save.catchError((Object _) {});
    return save;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
