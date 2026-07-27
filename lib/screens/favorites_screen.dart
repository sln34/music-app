import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/track_card.dart';
import 'track_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: _buildBody(context, favorites),
    );
  }

  Widget _buildBody(BuildContext context, FavoritesProvider favorites) {
    if (favorites.isLoading) {
      return const LoadingView(label: 'Loading favorites...');
    }
    if (favorites.error != null) {
      return ErrorView(message: favorites.error!, onRetry: favorites.retry);
    }
    if (favorites.favorites.isEmpty) {
      return const EmptyState(
        icon: Icons.favorite_border,
        message: 'No favorites yet — tap the heart on a track to save it here.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      itemCount: favorites.favorites.length,
      itemBuilder: (context, index) {
        final track = favorites.favorites[index];
        return Dismissible(
          key: ValueKey(track.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Theme.of(context).colorScheme.error,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (_) async {
            return await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Remove favorite?'),
                    content: Text('Remove "${track.name}" from your favorites?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
                    ],
                  ),
                ) ??
                false;
          },
          onDismissed: (_) => favorites.removeFavorite(track.id),
          child: TrackCard(
            track: track,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TrackDetailScreen(track: track)),
            ),
          ),
        );
      },
    );
  }
}
