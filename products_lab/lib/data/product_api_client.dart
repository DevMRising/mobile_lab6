import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import 'grocery_catalog.dart';

class ProductApiClient {
  ProductApiClient(this._client);
  final http.Client _client;

  Future<List<Product>> fetchProducts() async {
    final uri = Uri.https('dummyjson.com', '/products/category/groceries', {
      'limit': '0',
    });
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', uri);
    }
    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return supermarketProducts(json['products'] as List);
  }
}
