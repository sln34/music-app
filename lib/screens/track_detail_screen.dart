import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../providers/favorites_provider.dart';
import '../services/lastfm_service.dart';
import '../services/spotify_launcher_service.dart';

class TrackDetailScreen extends StatefulWidget {
  final Track track;

  const TrackDetailScreen({super.key, required this.track});

  @override
  State<TrackDetailScreen> createState() => _TrackDetailScreenState();
}

class _TrackDetailScreenState extends State<TrackDetailScreen> {
  final _lastFm = LastFmService();
  final _spotify = SpotifyLauncherService();
  late final Future<Map<String, dynamic>?> _infoFuture;

  @override
  void initState() {
    super.initState();
    _infoFuture = _lastFm.getTrackInfo(widget.track.artist, widget.track.name);
  }

  @override
  Widget build(BuildContext context) {
    final track = widget.track;
    final favorites = context.watch<FavoritesProvider>();
    final isFav = favorites.isFavorite(track.id);

    return Scaffold(
      appBar: AppBar(title: Text(track.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 220,
                height: 220,
                child: track.imageUrl == null || track.imageUrl!.isEmpty
                    ? Container(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.music_note, size: 64),
                      )
                    : CachedNetworkImage(
                        imageUrl: track.imageUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => Container(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.music_note, size: 64),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(track.name, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(track.artist, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
          if (track.discoveredMood != null) ...[
            const SizedBox(height: 8),
            Center(
              child: Chip(label: Text('Discovered via mood: ${track.discoveredMood}')),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: () => _spotify.openInSpotify(artist: track.artist, name: track.name),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open in Spotify'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () => favorites.toggleFavorite(track),
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.redAccent : null),
                label: Text(isFav ? 'Favorited' : 'Favorite'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FutureBuilder<Map<String, dynamic>?>(
            future: _infoFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final info = snapshot.data;
              if (info == null) return const SizedBox.shrink();

              final listeners = info['listeners'] as int?;
              final summary = info['summary'] as String?;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (listeners != null)
                    Text('$listeners listeners on Last.fm', style: Theme.of(context).textTheme.bodyMedium),
                  if (summary != null && summary.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      _stripHtml(summary),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _stripHtml(String input) => input.replaceAll(RegExp(r'<[^>]*>'), '').trim();
}
