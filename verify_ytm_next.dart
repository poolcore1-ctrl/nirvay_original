import 'dart:convert';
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

    final response = await http.post(
      uri,
      headers: _headers,
      body: jsonEncode(body),
    );

    return jsonDecode(response.body);
  }

  Future<void> testNext(String videoId) async {
    print('Testing next for: $videoId');
    try {
      final data = await _sendRequest('next', {
        'videoId': videoId,
      });

      // Save to file for inspection
      // print(jsonEncode(data));
      
      print('Top level keys: ${data.keys}');
      
      final contents = data['contents'];
      if (contents == null) {
        print('Contents is null');
        return;
      }
      
      final watchNext = contents['singleColumnMusicWatchNextResultsRenderer'];
      if (watchNext == null) {
        print('singleColumnMusicWatchNextResultsRenderer is null');
        print('Contents keys: ${contents.keys}');
        return;
      }
      
      print('watchNext keys: ${watchNext.keys}');
      final tabbed = watchNext['tabbedRenderer'];
      if (tabbed == null) {
        print('tabbedRenderer is null');
        return;
      }
      
      final watchNextTabbed = tabbed['watchNextTabbedResultsRenderer'];
      if (watchNextTabbed == null) {
        print('watchNextTabbedResultsRenderer is null');
        return;
      }
      
      final tabs = watchNextTabbed['tabs'] as List?;
      print('Tabs count: ${tabs?.length}');
      if (tabs != null && tabs.isNotEmpty) {
        final tab0 = tabs[0]['tabRenderer'];
        print('Tab 0 keys: ${tab0.keys}');
        final content = tab0['content'];
        if (content != null) {
          print('Content keys: ${content.keys}');
          final musicQueue = content['musicQueueRenderer'];
          if (musicQueue != null) {
             print('musicQueue keys: ${musicQueue.keys}');
             final qContent = musicQueue['content'];
             if (qContent != null) {
               print('qContent keys: ${qContent.keys}');
             }
          }
        }
      }

      print('Results found: ${results?.length}');
      if (results != null && results.isNotEmpty) {
        for (var i = 0; i < results.length; i++) {
           final renderer = results[i]['playlistPanelVideoRenderer'];
           if (renderer != null) {
             print('Track $i: ${renderer['title']?['runs']?[0]?['text']}');
           }
        }
      } else {
        print('Expected path failed.');
        final alternative = watchNext['tabbedRenderer']?['watchNextTabbedResultsRenderer']
            ?['tabs']?[0]?['tabRenderer']?['content']?['playlistPanelRenderer']?['contents'] as List?;
        print('Alternative path results found: ${alternative?.length}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }
}

void main() async {
  final client = YtmClient();
  await client.testNext('BaW_jenozKc'); // "Shape of You"
}
