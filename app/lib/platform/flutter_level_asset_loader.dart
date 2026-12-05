import 'package:flutter/services.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';

/// Loads bundled level JSON payloads through Flutter's [AssetBundle].
final class FlutterLevelAssetLoader implements ILevelAssetLoader {
  const FlutterLevelAssetLoader({
    this.bundle,
    this.assetPathsByGame = defaultAssetPathsByGame,
  });

  static const Map<String, List<String>> defaultAssetPathsByGame =
      <String, List<String>>{
        'hexa-sort': <String>[
          'assets/levels/sort/sort-001.json',
          'assets/levels/sort/sort-002.json',
          'assets/levels/sort/sort-003.json',
          'assets/levels/sort/sort-004.json',
          'assets/levels/sort/sort-005.json',
          'assets/levels/sort/sort-006.json',
          'assets/levels/sort/sort-007.json',
          'assets/levels/sort/sort-008.json',
          'assets/levels/sort/sort-009.json',
          'assets/levels/sort/sort-010.json',
        ],
      };

  final AssetBundle? bundle;
  final Map<String, List<String>> assetPathsByGame;

  @override
  Future<List<String>> loadLevelJsonStrings(GameId game) async {
    final paths = assetPathsByGame[game.value];
    if (paths == null || paths.isEmpty) {
      return const <String>[];
    }
    final resolvedBundle = bundle ?? rootBundle;
    final payloads = <String>[];
    for (final path in paths) {
      payloads.add(await resolvedBundle.loadString(path));
    }
    return List<String>.unmodifiable(payloads);
  }
}
