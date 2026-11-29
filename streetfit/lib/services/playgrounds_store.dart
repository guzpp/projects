import 'package:flutter/foundation.dart';

import '../models/playground.dart';
import 'playground_service.dart';

class PlaygroundsStore extends ChangeNotifier {
  List<Playground> _items = [];
  bool loading = false;
  String? error;

  List<Playground> get items => List.unmodifiable(_items);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      _items = await fetchPlaygrounds();
    } catch (e) {
      error = 'Неуспешно зареждане на площадките: $e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Подменя една площадка с обновената ѝ версия (същото id)
  void replace(Playground updated) {
    _items = _items.map((p) => p.id == updated.id ? updated : p).toList();
    notifyListeners();
  }
}

final playgroundsStore = PlaygroundsStore();