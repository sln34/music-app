import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/track.dart';

class LastFmException implements Exception {
  final String message;
  LastFmException(this.message);

  @override
  String toString() => message;
}

class LastFmService {
  Future<Map<String, dynamic>> _get(Map<String, String> params) async {
    final uri = Uri.parse(ApiConfig.lastFmBaseUrl).replace(queryParameters: {
      ...params,
      'api_key': ApiConfig.lastFmApiKey,
      'format': 'json',
    });

    late final http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 12));
    } catch (_) {
      throw LastFmException('Couldn\'t reach Last.fm. Check your connection and try again.');
    }

    if (response.statusCode != 200) {
      throw LastFmException('Last.fm returned an error (${response.statusCode}). Try again.');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (decoded.containsKey('error')) {
      throw LastFmException(decoded['message'] as String? ?? 'Last.fm request failed.');
    }
    return decoded;
  }

  Future<List<Track>> getTracksByMoodTag(String tag, {String? moodId, int limit = 30}) async {
    final json = await _get({
      'method': 'tag.gettoptracks',
      'tag': tag,
      'limit': '$limit',
    });

    final tracksField = (json['tracks'] as Map<String, dynamic>?)?['track'];
    final list = tracksField is List ? tracksField : <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map((item) => Track.fromTagJson(item, mood: moodId))
        .toList();
  }

  Future<List<Track>> searchTracks(String query, {int limit = 30}) async {
    final json = await _get({
      'method': 'track.search',
      'track': query,
      'limit': '$limit',
    });

    final results = json['results'] as Map<String, dynamic>?;
    final matches = results?['trackmatches'] as Map<String, dynamic>?;
    final tracksField = matches?['track'];
    final list = tracksField is List ? tracksField : <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map((item) => Track.fromSearchJson(item))
        .toList();
  }

  Future<Map<String, dynamic>?> getTrackInfo(String artist, String track) async {
    try {
      final json = await _get({
        'method': 'track.getInfo',
        'artist': artist,
        'track': track,
      });
      final info = json['track'] as Map<String, dynamic>?;
      if (info == null) return null;
      final listeners = int.tryParse(info['listeners']?.toString() ?? '');
      final summary = (info['wiki'] as Map<String, dynamic>?)?['summary'] as String?;
      return {'listeners': listeners, 'summary': summary};
    } catch (_) {
      return null;
    }
  }
}
