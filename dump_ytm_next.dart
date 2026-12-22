import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class YtmClient {
  static const String _baseUrl = 'https://music.youtube.com/youtubei/v1';
  static const String _apiKey = 'AIzaSyC9XL3ZjWddXya6X74dJoCTL-WEYFDNX30';
  
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Origin': 'https://music.youtube.com',
  };

  Map<String, dynamic> _getContext() {
    return {
      'client': {
        'clientName': 'WEB_REMIX',
        'clientVersion': '1.20240101.01.00',
        'hl': 'en',
        'gl': 'US',
        'userAgent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Safari/537.36',
      }
    };
  }

  Future<Map<String, dynamic>> _sendRequest(String endpoint, Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/$endpoint?key=$_apiKey');
    body['context'] ??= _getContext();

    final response = await http.post(
      uri,
      headers: _headers,
      body: jsonEncode(body),
    );

    return jsonDecode(response.body);
  }

  Future<void> dumpNext(String videoId) async {
    print('Dumping next for: $videoId');
    try {
      final data = await _sendRequest('next', {
        'videoId': videoId,
        'playlistId': 'RDAMVM$videoId',
      });

      final file = File('ytm_next_dump.json');
      await file.writeAsString(jsonEncode(data));
      print('Dumped to ytm_next_dump.json');
      
      print('Top keys: ${data.keys}');
    } catch (e) {
      print('Error: $e');
    }
  }
}

void main() async {
  final client = YtmClient();
  await client.dumpNext('BaW_jenozKc'); // "Shape of You"
}
