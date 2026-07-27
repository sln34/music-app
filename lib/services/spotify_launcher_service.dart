import 'package:url_launcher/url_launcher.dart';

class SpotifyLauncherService {
  Future<bool> openInSpotify({required String artist, required String name}) async {
    final query = Uri.encodeComponent('$artist $name');
    final uri = Uri.parse('https://open.spotify.com/search/$query');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
