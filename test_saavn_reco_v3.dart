import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> testReco(String songId, String name) async {
  print('--- Testing reco.getreco ($name) with ID: $songId ---');
  final url = Uri.parse('https://www.jiosaavn.com/api.php?__call=reco.getreco&_format=json&_marker=0&cc=in&pid=$songId');
  
  final response = await http.get(url, headers: {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Safari/537.36',
  });

  print('Status: ${response.statusCode}');
  print('Body Length: ${response.body.length}');
  print('Body: ${response.body}');
}

void main() async {
  await testReco('6o8JoQ8b', 'Perfect (Ed Sheeran)');
  await testReco('ZVp3csPE', 'PERFECT (Hindi)');
}
