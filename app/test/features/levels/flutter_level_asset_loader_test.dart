import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_engine/hexa_engine.dart';

import 'testing_api/sort_levels_testing_api.dart';

Directory _resolveDirectory(String subPath) {
  final inApp = Directory(subPath);
  if (inApp.existsSync()) return inApp;
  return Directory('app/$subPath');
}

Directory _resolveRootLevelsDirectory() {
  final fromApp = Directory('../assets/levels/sort');
  if (fromApp.existsSync()) return fromApp;
  return Directory('assets/levels/sort');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FR-007 / FR-018 · FlutterLevelAssetLoader & bundled Sort assets', () {
    test('should_load_all_ten_bundled_sort_levels_through_asset_level_source_when_using_root_bundle', () async {
      // Arrange
      final api = FlutterLevelAssetLoaderTestingApi().givenDefaultLoader();

      // Act
      await api.whenLoadingThroughAssetSource(HexaSortFactory.gameId);

      // Assert
      api.thenLoadedSetupsHaveIds(const <String>[
        'sort-001',
        'sort-002',
        'sort-003',
        'sort-004',
        'sort-005',
        'sort-006',
        'sort-007',
        'sort-008',
        'sort-009',
        'sort-010',
      ]);
    });

    test('should_keep_bundled_app_sort_assets_identical_to_root_assets_when_compared', () {
      // Arrange
      final appDir = _resolveDirectory('assets/levels/sort');
      final rootDir = _resolveRootLevelsDirectory();
      final fileNames = <String>[
        for (var i = 1; i <= 10; i++)
          'sort-${i.toString().padLeft(3, '0')}.json',
      ];

      // Act & Assert
      for (final name in fileNames) {
        final appFile = File('${appDir.path}/$name');
        final rootFile = File('${rootDir.path}/$name');
        expect(appFile.existsSync(), isTrue, reason: 'Missing $name in app');
        expect(rootFile.existsSync(), isTrue, reason: 'Missing $name in root');
        expect(
          appFile.readAsBytesSync(),
          orderedEquals(rootFile.readAsBytesSync()),
          reason: 'Byte mismatch for $name between root and app assets',
        );
      }
    });

    test(
      'should_load_json_strings_in_declared_order_when_using_injected_bundle',
      () async {
        // Arrange
        final entries = <String, String>{
          for (var i = 1; i <= 10; i++)
            'assets/levels/sort/sort-${i.toString().padLeft(3, '0')}.json':
                '{"order":$i}',
        };
        final api = FlutterLevelAssetLoaderTestingApi()
            .givenLoaderWithFakeBundle(entries);

        // Act
        await api.whenLoadingJsonStrings(HexaSortFactory.gameId);

        // Assert
        api.thenJsonStringsEqual(<String>[
          for (var i = 1; i <= 10; i++) '{"order":$i}',
        ]);
      },
    );

    test(
      'should_return_empty_list_when_game_id_has_no_declared_assets',
      () async {
        // Arrange
        final api = FlutterLevelAssetLoaderTestingApi().givenDefaultLoader();

        // Act
        await api.whenLoadingJsonStrings(const GameId('hexa-merge'));

        // Assert
        api.thenJsonStringsEqual(const <String>[]);
      },
    );
  });
}
