import 'package:flutter/foundation.dart';

import '../models/mood.dart';
import '../models/track.dart';
import '../services/lastfm_service.dart';

enum DiscoverMode { mood, search }

enum SortMode { defaultOrder, popularity, nameAZ, nameZA }

class DiscoverProvider extends ChangeNotifier {
  DiscoverProvider(this._service);

  final LastFmService _service;

  DiscoverMode mode = DiscoverMode.mood;
  Mood? selectedMood;
  String lastQuery = '';

  List<Track> _results = [];
  bool isLoading = false;
  String? error;

  SortMode sortMode = SortMode.defaultOrder;
  bool favoritesOnly = false;
  String localFilterText = '';

  int resultLimit = 30;

  void setResultLimit(int limit) {
    resultLimit = limit;
  }

  void setMode(DiscoverMode value) {
    mode = value;
    notifyListeners();
  }

  Future<void> loadByMood(Mood mood) async {
    mode = DiscoverMode.mood;
    selectedMood = mood;
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _results = await _service.getTracksByMoodTag(mood.lastFmTag, moodId: mood.id, limit: resultLimit);
    } catch (e) {
      error = e.toString();
      _results = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) return;
    mode = DiscoverMode.search;
    lastQuery = query;
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _results = await _service.searchTracks(query, limit: resultLimit);
    } catch (e) {
      error = e.toString();
      _results = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() async {
    if (mode == DiscoverMode.mood && selectedMood != null) {
      await loadByMood(selectedMood!);
    } else if (mode == DiscoverMode.search && lastQuery.isNotEmpty) {
      await search(lastQuery);
    }
  }

  void setSortMode(SortMode value) {
    sortMode = value;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    favoritesOnly = value;
    notifyListeners();
  }

  void setLocalFilterText(String value) {
    localFilterText = value;
    notifyListeners();
  }

  bool get hasSearchedOrPicked =>
      (mode == DiscoverMode.mood && selectedMood != null) ||
      (mode == DiscoverMode.search && lastQuery.isNotEmpty);

  bool get hasListenerData => _results.any((t) => t.listeners != null);

  List<Track> results({required bool Function(String id) isFavorite}) {
    var list = List<Track>.from(_results);

    if (favoritesOnly) {
      list = list.where((t) => isFavorite(t.id)).toList();
    }

    if (localFilterText.trim().isNotEmpty) {
      final needle = localFilterText.toLowerCase();
      list = list
          .where((t) => t.name.toLowerCase().contains(needle) || t.artist.toLowerCase().contains(needle))
          .toList();
    }

    switch (sortMode) {
      case SortMode.defaultOrder:
        break;
      case SortMode.popularity:
        list.sort((a, b) => (b.listeners ?? -1).compareTo(a.listeners ?? -1));
        break;
      case SortMode.nameAZ:
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case SortMode.nameZA:
        list.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
    }

    return list;
  }
}
