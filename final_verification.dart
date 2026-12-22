import 'package:nirvay/lib/services/ytm_client.dart';
import 'package:nirvay/lib/services/saavn_service.dart';
import 'dart:io';

void main() async {
  print('--- Verifying JioSaavnService ---');
  final saavn = JioSaavnService();
  final saavnResults = await saavn.getRelatedTracks('6o8JoQ8b'); // Perfect
  print('Saavn Related: ${saavnResults.length}');
  if (saavnResults.isNotEmpty) {
    print('First Track: ${saavnResults[0].title} - ${saavnResults[0].artist}');
  }

  print('\n--- Verifying YtmClient ---');
  final ytm = YtmClient();
  final ytmResults = await ytm.getRelatedTracks('Umqb9LGiRfM'); // Tum Hi Ho
  print('YTM Related: ${ytmResults.length}');
  if (ytmResults.isNotEmpty) {
    print('First Track: ${ytmResults[0].title} - ${ytmResults[0].artist}');
  }
}
