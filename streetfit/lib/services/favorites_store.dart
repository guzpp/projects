import 'package:flutter/foundation.dart';

import '../models/playground.dart';
import '../supabase_client.dart';

class FavoritesStore extends ChangeNotifier {
  List<Playground> _items = [];
  bool loading = false;
  String? error;

  List<Playground> get items => List.unmodifiable(_items);

  bool isFavorite(String playgroundId) =>
      _items.any((p) => p.id == playgroundId);

  /// Зарежда любимите на текущия потребител от базата
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final rows = await supabase
          .from('favorites')
          .select(
            'playgrounds(*, playground_equipment(quantity, equipment_types(name)))'
            'playground_stats(avg_rating, ratings_count))',
          )
          .order('created_at', ascending: false);

      _items = rows
          .map((row) =>
              Playground.fromMap(row['playgrounds'] as Map<String, dynamic>))
          .toList();
    } catch (e) {
      error = 'Неуспешно зареждане на любимите: $e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Добавя или маха площадка. Връща текст на грешка, или null при успех.
  Future<String?> toggle(Playground p) async {
    final wasFavorite = isFavorite(p.id);

    // 1. Оптимистично: променяме екрана веднага
    if (wasFavorite) {
      _items = _items.where((x) => x.id != p.id).toList();
    } else {
      _items = [p, ..._items];
    }
    notifyListeners();

    // 2. После пращаме заявката
    try {
      if (wasFavorite) {
        await supabase.from('favorites').delete().eq('playground_id', p.id);
      } else {
        await supabase.from('favorites').insert({'playground_id': p.id});
      }
      return null;
    } catch (_) {
      // 3. Не успя: връщаме предишното състояние
      if (wasFavorite) {
        _items = [p, ..._items];
      } else {
        _items = _items.where((x) => x.id != p.id).toList();
      }
      notifyListeners();
      return 'Неуспешна промяна. Провери връзката и опитай пак.';
    }
  }
    /// Подменя площадка в любимите с обновената ѝ версия (ако е там)
  void replace(Playground updated) {
    if (!isFavorite(updated.id)) return;
    _items = _items.map((p) => p.id == updated.id ? updated : p).toList();
    notifyListeners();
  }

  /// Изчиства при изход, за да не види следващият потребител чужди любими
  void clear() {
    _items = [];
    error = null;
    loading = false;
  }
}

/// Един общ обект за цялото приложение (като `supabase`)
final favoritesStore = FavoritesStore();