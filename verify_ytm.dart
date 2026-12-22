import 'lib/services/ytm_client.dart';

void main() async {
  final client = YtmClient();
  final query = 'Blinding Lights';
  print('Step 1: Testing Search for "$query"...');
  
  try {
    final results = await client.searchSongs(query);
    if (results.isEmpty) {
      print('FAILURE: No search results found.');
      return;
    }
    
    final track = results.first;
    print('SUCCESS: Found track:');
    print('  - ID: ${track.id}');
    print('  - Title: ${track.title}');
    print('  - Artist: ${track.artist}');
    print('  - Album: ${track.album}');
    print('  - Art: ${track.albumArtUrl}');
    
    print('\nStep 2: Testing Audio URL for ID: ${track.id}...');
    final audioUrl = await client.getAudioUrl(track.id);
    
    if (audioUrl != null) {
      print('SUCCESS: Audio URL found: $audioUrl');
    } else {
      print('FAILURE: Audio URL extraction failed.');
    }
  } catch (e) {
    print('ERROR: $e');
  }
}
