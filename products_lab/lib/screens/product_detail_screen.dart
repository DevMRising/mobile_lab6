import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/product_state.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_image.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.state,
  });
  final Product product;
  final ProductState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('О продукте'),
        actions: [FavoriteButton(state: state, id: product.id)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (state.showsImage(product.id)) ...[
                SizedBox(
                  height: 260,
                  child: ProductImage(
                    url: product.images.isEmpty
                        ? product.thumbnail
                        : product.images.first,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(product.categoryLabel, style: theme.textTheme.labelLarge),
              const SizedBox(height: 6),
              Text(product.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 18,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    product.formattedPrice,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber),
                      Text(' ${product.rating.toStringAsFixed(1)} / 5'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Описание', style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(product.description),
              const Divider(height: 32),
              if (product.brand != null) Text('Бренд: ${product.brand}'),
              Text('В наличии: ${product.stock} шт.'),
            ],
          ),
        ),
      ),
    );
  }
}
