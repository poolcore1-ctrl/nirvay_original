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
    final date = DateTime.now().toIso8601String().split('T')[0].replaceAll('-', '');
    return {
      'client': {
        'clientName': 'WEB_REMIX',
        'clientVersion': '1.$date.01.00',
        'hl': 'en',
        'gl': 'US',
      }
    };
  }

  Future<Map<String, dynamic>> _sendRequest(String endpoint, Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl/$endpoint?key=$_apiKey');
    body['context'] ??= _getContext();
    final response = await http.post(uri, headers: _headers, body: jsonEncode(body));
    return jsonDecode(response.body);
  }

  Future<void> testBrowse(String browseId) async {
    print('Testing browse for: $browseId');
    final data = await _sendRequest('browse', {
      'browseId': browseId,
    });
    
    final file = File('ytm_browse_dump.json');
    file.writeAsStringSync(jsonEncode(data));
    print('Dumped browse response to ytm_browse_dump.json');
    
    final List renderers = [];
    _findRenderers(data, 'musicResponsiveListItemRenderer', renderers);
    print('Results found: ${renderers.length}');
    
    for (var i = 0; i < renderers.length && i < 5; i++) {
       final renderer = renderers[i];
       print('Item $i: ${renderer['flexColumns']?[0]?['musicResponsiveListItemFlexColumnRenderer']?['text']?['runs']?[0]?['text']}');
    }
  }

  void _findRenderers(dynamic obj, String targetKey, List results) {
    if (obj is Map) {
      if (obj.containsKey(targetKey)) results.add(obj[targetKey]);
      for (var value in obj.values) _findRenderers(value, targetKey, results);
    } else if (obj is List) {
      for (var item in obj) _findRenderers(item, targetKey, results);
    }
  }
}

void main() async {
  final client = YtmClient();
  // Browse ID from previous next dump
  await client.testBrowse('MPTRt_07JiisB3PHt-5');
}
