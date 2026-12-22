import 'package:encrypt/encrypt.dart' as enc;
import 'package:encrypt/encrypt.dart'; // Import without prefix to check visibility

void main() {
  print('Testing DES Constructor...');
  try {
      print('AES Type: ${enc.AES}');
      print('AES exists. checking DES variants...');
      
      // Try variants
      // print('Des Type: ${enc.Des}'); // Commented out to prevent compile error if missing
      
      print('AESMode values: ${enc.AESMode.values}');
      
  } catch (e) {
    print('Error caught: $e');
  }
}
