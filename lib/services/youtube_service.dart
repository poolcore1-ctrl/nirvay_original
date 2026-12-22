import 'ytm_client.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../models/music_track.dart';

class YouTubeService {
  final _yt = YoutubeExplode();
  final _ytm = YtmClient();

  Future<List<MusicTrack>> search(String query) async {
    return _ytm.searchSongs(query);
  }

  Future<List<MusicTrack>> searchAlbums(String query) async {
    return _ytm.searchAlbums(query);
  }

  Future<List<MusicTrack>> searchArtists(String query) async {
    return _ytm.searchArtists(query);
  }

  Future<List<MusicTrack>> searchPlaylists(String query) async {
    return _ytm.searchPlaylists(query);
  }

  Future<List<MusicTrack>> getCharts() async {
    return search('Top 100 Music');
  }

  Future<List<MusicTrack>> getNewReleases() async {
    return search('New Music Releases');
  }

  Future<List<MusicTrack>> getArtistTracks(String artistName) async {
    return search(artistName);
  }

  Future<List<MusicTrack>> getAlbumTracks(String albumName, String artistName, {String? albumId}) async {
    if (albumId != null && albumId.isNotEmpty) {
      return _ytm.getAlbumDetails(albumId);
    }
    return search('$albumName $artistName');
  }

  Future<List<MusicTrack>> getRelatedTracks(String videoId) async {
    return _ytm.getRelatedTracks(videoId);
  }

  Future<List<MusicTrack>> getPlaylistTracks(String playlistId) async {
    return _ytm.getPlaylistTracks(playlistId);
  }

  Future<String> getAudioStreamUrl(String videoId) async {
    final manifest = await _yt.videos.streamsClient.getManifest(videoId, ytClients: [YoutubeApiClient.androidVr]);
    final audioStream = manifest.audioOnly.withHighestBitrate();
    return audioStream.url.toString();
  }

  void dispose() {
    _yt.close();
  }
}
