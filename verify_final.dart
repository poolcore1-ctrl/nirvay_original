import 'lib/services/youtube_service.dart';

void main() async {
  final service = YouTubeService();
  final query = 'Kesariya';
  print('Step 1: Testing YTM Search for "$query"...');
  
  try {
    final results = await service.search(query);
    if (results.isEmpty) {
      print('FAILURE: No results found.');
      return;
    }
    
    final track = results.first;
    print('SUCCESS: Found track:');
    print('  - Title: ${track.title}');
    print('  - Artist: ${track.artist}');
    print('  - Album: ${track.album}');
    print('  - Duration: ${track.duration}');
    
    print('\nStep 2: Testing Audio Stream for ID: ${track.id}...');
    final audioUrl = await service.getAudioStreamUrl(track.id);
    
    if (audioUrl.isNotEmpty && audioUrl.startsWith('http')) {
      print('SUCCESS: Audio stream found: ${audioUrl.substring(0, 50)}...');
    } else {
      print('FAILURE: Invalid or empty audio URL.');
    }
  } catch (e) {
    print('ERROR: $e');
  } finally {
    service.dispose();
  }
}
