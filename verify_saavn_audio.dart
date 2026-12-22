import 'lib/services/saavn_service.dart';

void main() async {
  final service = JioSaavnService();
  const songId = '3ZgZzX6a'; // Believer
  print('Fetching Audio URL for Song ID: $songId');
  
  final url = await service.getAudioStreamUrl(songId);
  
  if (url != null) {
    print('SUCCESS: Audio URL found: $url');
  } else {
    print('FAILURE: Audio URL not found.');
  }
}
