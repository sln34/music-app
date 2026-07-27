import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/mood.dart';
import '../providers/discover_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/mood_chip.dart';
import '../widgets/result_toolbar.dart';
import '../widgets/track_card.dart';
import 'track_detail_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DiscoverProvider>();
    final favorites = context.watch<FavoritesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SegmentedButton<DiscoverMode>(
              segments: const [
                ButtonSegment(value: DiscoverMode.mood, label: Text('By Mood'), icon: Icon(Icons.mood)),
                ButtonSegment(value: DiscoverMode.search, label: Text('Search'), icon: Icon(Icons.search)),
              ],
              selected: {provider.mode},
              onSelectionChanged: (selection) => provider.setMode(selection.first),
            ),
          ),
          if (provider.mode == DiscoverMode.mood) _buildMoodPicker(provider) else _buildSearchBar(provider),
          const Divider(height: 1),
          if (provider.hasSearchedOrPicked && !provider.isLoading && provider.error == null)
            ResultToolbar(provider: provider),
          Expanded(child: _buildResults(provider, favorites)),
        ],
      ),
    );
  }

  Widget _buildMoodPicker(DiscoverProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: Mood.all.length,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 110,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.95,
        ),
        itemBuilder: (context, index) {
          final mood = Mood.all[index];
          return MoodChip(
            mood: mood,
            selected: provider.selectedMood?.id == mood.id,
            onTap: () => provider.loadByMood(mood),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar(DiscoverProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search any song or artist...',
          prefixIcon: const Icon(Icons.search),
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: () => provider.search(_searchController.text),
          ),
        ),
        onSubmitted: provider.search,
      ),
    );
  }

  Widget _buildResults(DiscoverProvider provider, FavoritesProvider favorites) {
    if (!provider.hasSearchedOrPicked) {
      return const EmptyState(
        icon: Icons.explore_outlined,
        message: 'Pick a mood above or search for a song to get started.',
      );
    }

    if (provider.isLoading) {
      return const LoadingView(label: 'Finding tracks...');
    }

    if (provider.error != null) {
      return ErrorView(message: provider.error!, onRetry: provider.retry);
    }

    final results = provider.results(isFavorite: favorites.isFavorite);

    if (results.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off,
        message: 'No tracks found. Try another mood, search, or loosen your filters.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 12),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final track = results[index];
        return TrackCard(
          track: track,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => TrackDetailScreen(track: track)),
          ),
        );
      },
    );
  }
}
