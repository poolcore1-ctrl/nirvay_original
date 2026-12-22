import 'dart:convert';
import 'dart:io';

void printKeys(dynamic obj, [String path = '']) {
  if (obj is Map) {
    for (var key in obj.keys) {
      printKeys(obj[key], path.isEmpty ? key : '$path.$key');
    }
  } else if (obj is List) {
    print('$path (List with ${obj.length} items)');
    if (obj.isNotEmpty) {
      printKeys(obj[0], '$path[0]');
    }
  } else {
    // print('$path: $obj');
  }
}

void main() {
  final file = File('ytm_next_dump.json');
  final json = jsonDecode(file.readAsStringSync());
  printKeys(json);
}
