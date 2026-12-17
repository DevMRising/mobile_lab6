import '../models/product.dart';
import 'product_api_client.dart';

class ProductRepository {
  const ProductRepository(this._api);
  final ProductApiClient _api;
  Future<List<Product>> getProducts() => _api.fetchProducts();
}
