import 'package:flutter/foundation.dart';

import '../models/track.dart';
import '../services/database_service.dart';

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._db) {
    _load();
  }

  final DatabaseService _db;

  List<Track> favorites = [];
  bool isLoading = true;
  String? error;

  Future<void> _load() async {
    isLoading = true;
    notifyListeners();
    try {
      favorites = await _db.getAllFavorites();
      error = null;
    } catch (e) {
      error = 'Couldn\'t load your favorites.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => _load();

  bool isFavorite(String id) => favorites.any((t) => t.id == id);

  Future<void> toggleFavorite(Track track) async {
    if (isFavorite(track.id)) {
      await _db.removeFavorite(track.id);
    } else {
      await _db.insertFavorite(track);
    }
    await _load();
  }

  Future<void> removeFavorite(String id) async {
    await _db.removeFavorite(id);
    await _load();
  }

  Future<void> clearAll() async {
    await _db.clearFavorites();
    await _load();
  }
}
