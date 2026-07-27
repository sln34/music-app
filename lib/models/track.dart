class Track {
  final String name;
  final String artist;
  final String? album;
  final String? imageUrl;
  final int? listeners;
  final int? rank;
  final String? lastFmUrl;
  final String? discoveredMood;

  Track({
    required this.name,
    required this.artist,
    this.album,
    this.imageUrl,
    this.listeners,
    this.rank,
    this.lastFmUrl,
    this.discoveredMood,
  });

  String get id => '${artist.toLowerCase()}::${name.toLowerCase()}';

  Track copyWith({String? discoveredMood}) {
    return Track(
      name: name,
      artist: artist,
      album: album,
      imageUrl: imageUrl,
      listeners: listeners,
      rank: rank,
      lastFmUrl: lastFmUrl,
      discoveredMood: discoveredMood ?? this.discoveredMood,
    );
  }

  static String? _bestImage(dynamic imageField) {
    if (imageField is! List) return null;
    for (final size in ['extralarge', 'large', 'medium', 'small']) {
      for (final entry in imageField) {
        if (entry is Map &&
            entry['size'] == size &&
            entry['#text'] != null &&
            (entry['#text'] as String).isNotEmpty) {
          return entry['#text'] as String;
        }
      }
    }
    return null;
  }

  static int? _tryInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  factory Track.fromTagJson(Map<String, dynamic> json, {String? mood}) {
    final artistField = json['artist'];
    final artistName = artistField is Map
        ? (artistField['name'] as String? ?? 'Unknown Artist')
        : (artistField as String? ?? 'Unknown Artist');
    return Track(
      name: json['name'] as String? ?? 'Unknown Track',
      artist: artistName,
      imageUrl: _bestImage(json['image']),
      listeners: _tryInt(json['listeners']),
      rank: _tryInt((json['@attr'] as Map?)?['rank']),
      lastFmUrl: json['url'] as String?,
      discoveredMood: mood,
    );
  }

  factory Track.fromSearchJson(Map<String, dynamic> json) {
    return Track(
      name: json['name'] as String? ?? 'Unknown Track',
      artist: json['artist'] as String? ?? 'Unknown Artist',
      imageUrl: _bestImage(json['image']),
      listeners: _tryInt(json['listeners']),
      lastFmUrl: json['url'] as String?,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'name': name,
      'artist': artist,
      'album': album,
      'imageUrl': imageUrl,
      'lastFmUrl': lastFmUrl,
      'mood': discoveredMood,
      'addedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }

  factory Track.fromDbMap(Map<String, dynamic> map) {
    return Track(
      name: map['name'] as String,
      artist: map['artist'] as String,
      album: map['album'] as String?,
      imageUrl: map['imageUrl'] as String?,
      lastFmUrl: map['lastFmUrl'] as String?,
      discoveredMood: map['mood'] as String?,
    );
  }
}
