
import 'dart:convert';
import 'dart:io';

void main() {
  final File jsonFile = File('.flutter-plugins-dependencies');
  if (!jsonFile.existsSync()) {
    print('Error: .flutter-plugins-dependencies not found.');
    exit(1);
  }

  final String content = jsonFile.readAsStringSync();
  final Map<String, dynamic> json = jsonDecode(content);
  final Map<String, dynamic> plugins = json['plugins'] ?? {};
  final List<dynamic> androidPlugins = plugins['android'] ?? [];

  final File propertiesFile = File('.flutter-plugins');
  final StringBuffer buffer = StringBuffer();

  for (final dynamic plugin in androidPlugins) {
    if (plugin is Map) {
      final String name = plugin['name'];
      final String path = plugin['path'];
      buffer.writeln('$name=$path');
    }
  }

  propertiesFile.writeAsStringSync(buffer.toString());
  print('Successfully generated .flutter-plugins from .flutter-plugins-dependencies');
}
