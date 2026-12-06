import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:hexablock/features/merge/hexa_merge_module.dart';
import 'package:hexablock/features/sort/hexa_sort_module.dart';
import 'package:hexablock/presentation/game/hexa_lines_module.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FR-013 · Bundled audio WAV assets parity', () {
    test(
      'should_bundle_valid_wav_files_for_all_variant_sounds_and_defaults',
      () async {
        // Arrange
        final sortModule = HexaSortModule(clockFactory: StopwatchClock.new);
        final requiredAssets = <String>{
          ...const HexaLinesModule().sounds.values,
          ...sortModule.sounds.values,
          ...const HexaMergeModule().sounds.values,
          AudioManager.defaultEventSound,
          AudioManager.defaultMusicAsset,
        };

        // Act & Assert
        expect(requiredAssets, hasLength(11));
        for (final asset in requiredAssets) {
          final bytes = await rootBundle.load('assets/$asset');
          final raw = bytes.buffer.asUint8List();
          expect(
            raw.length,
            greaterThan(44),
            reason: 'WAV header + PCM samples required for $asset',
          );
          expect(ascii.decode(raw.sublist(0, 4)), 'RIFF', reason: asset);
          expect(ascii.decode(raw.sublist(8, 12)), 'WAVE', reason: asset);
        }
      },
    );
  });
}
