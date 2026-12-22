import 'dart:convert';
import 'dart:io';
import 'package:nirvay/lib/services/ytm_client.dart';
import 'package:nirvay/lib/models/music_track.dart';

void main() async {
  final client = YtmClient();
  final videoId = 'BaW_jenozKc';
  print('Testing next for: $videoId');
  
  try {
    final results = await client.getRelatedTracks(videoId);
    print('Results found: ${results.length}');
    
    for (var i = 0; i < results.length; i++) {
       print('Track $i: ${results[i].title} - ${results[i].artist}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
