import 'package:flutter/material.dart';

import '../state/product_state.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.state, required this.id});
  final ProductState state;
  final int id;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) {
      final selected = state.isFavorite(id);
      return IconButton(
        tooltip: selected ? 'Убрать из избранного' : 'В избранное',
        icon: Icon(
          selected ? Icons.favorite : Icons.favorite_border,
          color: selected ? Colors.red : null,
        ),
        onPressed: () async {
          try {
            await state.toggleFavorite(id);
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Не удалось сохранить избранное')),
              );
            }
          }
        },
      );
    },
  );
}
