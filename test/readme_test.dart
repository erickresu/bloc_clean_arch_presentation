import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keeps README.md in step with the code. If this fails, update the README.
void main() {
  final readme = File('README.md').readAsStringSync();
  final files = {
    for (final folder in ['lib', 'test', 'integration_test'])
      for (final entity in Directory(folder).listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart'))
          entity.uri.pathSegments.last,
  };
  final mentioned = {
    for (final match in RegExp(r'\w+\.dart\b').allMatches(readme)) match[0]!,
  };

  test('README mentions every Dart file', () {
    expect(files.difference(mentioned), isEmpty);
  });

  test('README mentions no Dart file that is gone', () {
    expect(mentioned.difference(files), isEmpty);
  });
}
