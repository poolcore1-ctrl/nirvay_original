import 'package:nirvay/lib/services/ytm_client.dart';
import 'package:nirvay/lib/services/saavn_service.dart';

void main() async {
  print('--- Testing YTM Up Next ---');
  final ytm = YtmClient();
  final ytmRelated = await ytm.getRelatedTracks('Umqb9LGiRfM'); // Tum Hi Ho
  print('YTM Related Tracks: ${ytmRelated.length}');
  if (ytmRelated.isNotEmpty) {
    print('First YTM Reco: ${ytmRelated[0].title} - ${ytmRelated[0].artist} (${ytmRelated[0].id})');
  }

  print('\n--- Testing Saavn Up Next ---');
  final saavn = JioSaavnService();
  final saavnRelated = await saavn.getRelatedTracks('6o8JoQ8b'); // Perfect
  print('Saavn Related Tracks: ${saavnRelated.length}');
  if (saavnRelated.isNotEmpty) {
    print('First Saavn Reco: ${saavnRelated[0].title} - ${saavnRelated[0].artist} (${saavnRelated[0].id})');
  }
}
