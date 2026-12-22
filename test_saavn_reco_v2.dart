import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> testReco(String songId, String name, {String? ctx}) async {
  print('--- Testing reco.getreco ($name) with ctx=$ctx ---');
  var urlStr = 'https://www.jiosaavn.com/api.php?__call=reco.getreco&_format=json&_marker=0&cc=in&pid=$songId';
  if (ctx != null) {
     urlStr += '&ctx=$ctx';
  }
  final url = Uri.parse(urlStr);
  
  final response = await http.get(url, headers: {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Safari/537.36',
  });

  print('Status: ${response.statusCode}');
  print('Body Length: ${response.body.length}');
  if (response.body.length < 500) {
    print('Body: ${response.body}');
  } else {
    print('Body (first 100): ${response.body.substring(0, 100)}');
  }
}

void main() async {
  // Perfect by Ed Sheeran
  await testReco('z-S9sc_L', 'Perfect');
  await testReco('z-S9sc_L', 'Perfect', ctx: 'android');
  await testReco('z-S9sc_L', 'Perfect', ctx: 'web6dot0');
}
