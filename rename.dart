import 'dart:io';

void main() {
  final dir = Directory('.');
  final files = dir.listSync(recursive: true).whereType<File>();
  
  for (final file in files) {
    final path = file.path;
    if (path.contains('.git') || path.contains('.dart_tool') || path.contains('build') || path.contains('.idea')) continue;
    if (path.endsWith('.png') || path.endsWith('.jpg') || path.endsWith('.jpeg') || path.endsWith('.ico') || path.endsWith('.zip')) continue;
    
    try {
      String content = file.readAsStringSync();
      bool changed = false;
      
      if (content.contains('ElectraNav')) {
        if (path.endsWith('pubspec.yaml') || path.endsWith('CMakeLists.txt') || path.contains('linux') || path.contains('windows') || path.contains('macos')) {
           content = content.replaceAll('ElectraNav', 'electranav');
        } else if (path.endsWith('AndroidManifest.xml')) {
           content = content.replaceAll('android:label="ElectraNav"', 'android:label="ElectraNav"');
           content = content.replaceAll('ElectraNav', 'electranav');
        } else {
           content = content.replaceAll('ElectraNav', 'ElectraNav');
        }
        changed = true;
      }
      
      if (content.contains('ElectraNav')) {
        content = content.replaceAll('ElectraNav', 'ElectraNav');
        changed = true;
      }
      
      if (content.contains('Nikhil Murugan')) {
        content = content.replaceAll('Nikhil Murugan', 'Nikhil Murugan');
        changed = true;
      }
      
      if (content.contains('nikhilmurugan1@gmail.com')) {
        content = content.replaceAll('nikhilmurugan1@gmail.com', 'nikhilmurugan1@gmail.com');
        changed = true;
      }
      
      if (changed) {
        file.writeAsStringSync(content);
        stdout.writeln('Updated: ${file.path}');
      }
    } catch (e) {
      // Ignore
    }
  }
}
