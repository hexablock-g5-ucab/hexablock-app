import 'dart:io';

import 'package:test/test.dart';

/// Fails if the application layer (Layer 2) imports anything but the engine.
void main() {
  group('Architecture · hexa_application', () {
    test('should_import_only_the_engine_and_meta_when_scanning_application_sources', () {
      // Arrange
      final forbidden = RegExp(
        r'''(import|export)\s+['"]package:(?!hexa_application/|hexa_engine/|meta/)''',
      );
      final sources = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));

      // Act
      final offenders = [
        for (final f in sources)
          if (forbidden.hasMatch(f.readAsStringSync())) f.path,
      ];

      // Assert
      expect(offenders, isEmpty, reason: 'Layer 2 depends only on Layer 1');
    });
  });
}
