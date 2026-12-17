import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'data/favorites_store.dart';
import 'data/product_api_client.dart';
import 'data/product_repository.dart';
import 'screens/product_list_screen.dart';
import 'state/product_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(ProductsApp(preferences: preferences));
}

class ProductsApp extends StatefulWidget {
  const ProductsApp({super.key, required this.preferences});
  final SharedPreferences preferences;

  @override
  State<ProductsApp> createState() => _ProductsAppState();
}

class _ProductsAppState extends State<ProductsApp> {
  final _client = http.Client();
  late final ProductState _state;

  @override
  void initState() {
    super.initState();
    _state = ProductState(
      ProductRepository(ProductApiClient(_client)),
      FavoritesStore(widget.preferences),
    );
    _state.load();
  }

  @override
  void dispose() {
    _state.dispose();
    _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Справочник продуктов',
    theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
    home: ProductListScreen(state: _state),
  );
}
