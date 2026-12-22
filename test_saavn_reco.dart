import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final songId = '3_689163'; // "Perfect" by Ed Sheeran
  final songId2 = '8mms64G_'; // A popular Bollywood song ID
  final baseUrl = 'https://www.jiosaavn.com/api.php';
  
  print('--- Testing reco.getreco (Perfect) ---');
  final recoUrl = Uri.parse('$baseUrl?__call=reco.getreco&_format=json&_marker=0&cc=in&pid=$songId&ctx=android&api_version=4');
  final recoResponse = await http.get(recoUrl, headers: {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Safari/537.36',
  });
  
  print('Status: ${recoResponse.statusCode}');
  print('Body: ${recoResponse.body.length > 500 ? recoResponse.body.substring(0, 500) : recoResponse.body}');

  print('\n--- Testing reco.getreco (Tum Hi Ho) ---');
  final recoUrl2 = Uri.parse('$baseUrl?__call=reco.getreco&_format=json&_marker=0&cc=in&pid=$songId2&ctx=android&api_version=4');
  final recoResponse2 = await http.get(recoUrl2, headers: {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Safari/537.36',
  });
  
  print('Status: ${recoResponse2.statusCode}');
  print('Body: ${recoResponse2.body.length > 500 ? recoResponse2.body.substring(0, 500) : recoResponse2.body}');
}
