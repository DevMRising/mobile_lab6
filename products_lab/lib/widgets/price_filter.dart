import 'package:flutter/material.dart';

import '../state/product_state.dart';

class PriceFilter extends StatelessWidget {
  const PriceFilter({super.key, required this.state});
  final ProductState state;

  String _money(double value) => '\$${value.toStringAsFixed(2)}';

  Future<void> _open(BuildContext context) async {
    final ceiling = state.priceCeiling;
    final selected = state.priceRange;
    var values = RangeValues(
      (selected?.min ?? 0).clamp(0, ceiling).toDouble(),
      (selected?.max ?? ceiling).clamp(0, ceiling).toDouble(),
    );

    final result = await showDialog<RangeValues>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          scrollable: true,
          title: const Text('Диапазон цен'),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('От ${_money(values.start)}'),
                    Text('До ${_money(values.end)}'),
                  ],
                ),
                RangeSlider(
                  min: 0,
                  max: ceiling,
                  divisions: (ceiling * 100).round(),
                  values: values,
                  labels: RangeLabels(
                    _money(values.start),
                    _money(values.end),
                  ),
                  onChanged: (range) => setState(() {
                    values = RangeValues(
                      double.parse(range.start.toStringAsFixed(2)),
                      double.parse(range.end.toStringAsFixed(2)),
                    );
                  }),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, RangeValues(0, ceiling)),
              child: const Text('Сбросить'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, values),
              child: const Text('Применить'),
            ),
          ],
        ),
      ),
    );

    if (result == null || !context.mounted) return;
    state.setPriceRange(
      result.start == 0 && result.end == ceiling
          ? null
          : (min: result.start, max: result.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    final range = state.priceRange;
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: state.hasProducts && !state.loading && state.error == null
                ? () => _open(context)
                : null,
            icon: const Icon(Icons.tune, size: 18),
            label: Text(
              range == null
                  ? 'Цена'
                  : '${_money(range.min)} – ${_money(range.max)}',
            ),
          ),
          if (range != null)
            IconButton(
              tooltip: 'Сбросить диапазон цен',
              onPressed: () => state.setPriceRange(null),
              icon: const Icon(Icons.close, size: 18),
            ),
        ],
      ),
    );
  }
}
