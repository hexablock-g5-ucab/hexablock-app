import 'dart:io';

import 'package:test/test.dart';

/// Fails if the adapters import Flutter: CI runs `dart test` here, so the
/// package must stay pure Dart (ADR-0004). Platform plugins live in `app/`.
void main() {
  group('Architecture · hexa_infrastructure', () {
    test('should_import_no_flutter_when_scanning_infrastructure_sources', () {
      // Arrange
      final forbidden = RegExp(
        r'''(import|export)\s+['"](package:flutter|dart:ui)''',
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
      expect(offenders, isEmpty, reason: 'hexa_infrastructure is pure Dart');
    });
  });
}
