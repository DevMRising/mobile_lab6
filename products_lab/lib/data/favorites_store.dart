import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStore {
  const FavoritesStore(this._preferences);
  final SharedPreferences _preferences;
  static const _key = 'favorite_product_ids';

  Set<int> read() => (_preferences.getStringList(_key) ?? [])
      .map(int.tryParse)
      .whereType<int>()
      .toSet();

  Future<void> save(Set<int> ids) async {
    final saved = await _preferences.setStringList(
      _key,
      ids.map((id) => id.toString()).toList(),
    );
    if (!saved) throw StateError('Не удалось сохранить избранное');
  }
}
