import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Reads the release manifest that `flutter build apk` packages.
final class AndroidManifestTestApi {
  static const _mainManifest = 'android/app/src/main/AndroidManifest.xml';

  String? _application;

  AndroidManifestTestApi whenReadingTheReleaseManifest() {
    final manifest = File(_mainManifest).readAsStringSync();
    _application = RegExp(r'<application\b[^>]*>')
        .firstMatch(manifest)
        ?.group(0);
    return this;
  }

  /// Android Auto Backup is off, so a reinstall cannot bring back the
  /// previous account's database (UC-003 BR-003-13).
  AndroidManifestTestApi thenAutoBackupIsDisabled() {
    expect(_application, contains('android:allowBackup="false"'));
    return this;
  }
}
