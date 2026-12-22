import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final encryptedUrl = "ID2ieOjCrwfgWvL5sXl4B1ImC5QfbsDyjLJatj30eCYo8W/T/nVreaZTbB+LPRvCYdcDxZKjYlxdk812I6LIsBw7tS9a8Gtq"; 
  
  try {
    print('\n--- Testing generateAuthToken API ---');
    
    final baseUrl = 'https://www.jiosaavn.com/api.php';
    final url = Uri.parse('$baseUrl?__call=song.generateAuthToken&_format=json&_marker=0&cc=in&includeMetaTags=1&url=${Uri.encodeComponent(encryptedUrl)}&bitrate=320&api_version=4');
    
    print('Calling API: $url');
    final response = await http.get(url, headers: {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    });
    
    print('API Status Code: ${response.statusCode}');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('API Response: $data');
      
      final authUrl = data['auth_url']?.toString();
      if (authUrl != null) {
        print('SUCCESS! Auth URL found: $authUrl');
        
        print('Probing Auth URL...');
        final probeResponse = await http.head(Uri.parse(authUrl));
        print('Probe Status Code: ${probeResponse.statusCode}');
        print('Probe Headers: ${probeResponse.headers}');
      } else {
        print('auth_url not found in response.');
      }
    } else {
      print('API Error Body: ${response.body}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
