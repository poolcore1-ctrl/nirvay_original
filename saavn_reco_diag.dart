import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final songId = 'ecP8EX0Q';
  final baseUrl = 'https://www.jiosaavn.com/api.php';
  
  print('Testing Saavn Reco for: $songId');
  
  // Try with various parameters
  final variants = [
    '',
    '&api_version=4',
    '&api_version=4&ctx=web6dot0',
    '&ctx=web6dot0',
  ];
  
  for (var variant in variants) {
    final url = Uri.parse('$baseUrl?__call=reco.getreco&_format=json&_marker=0&cc=in&pid=$songId$variant');
    print('\nTrying: $variant');
    final res = await http.get(url, headers: {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Safari/537.36',
    });
    
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (data is List) {
        print('Success: ${data.length} tracks');
      } else if (data is Map && data.containsKey('results')) {
         print('Success (Map): ${(data['results'] as List).length} tracks');
      } else {
        print('Empty or different format: ${res.body.substring(0, res.body.length > 100 ? 100 : res.body.length)}');
      }
    } else {
      print('Failed: ${res.statusCode}');
    }
  }
}
