import 'dart:convert';
import 'dart:io';

/// Object Mother supplying valid, boundary and bundled Sort level JSONs.
abstract final class SortLevelJsonMother {
  static Map<String, Object> validScoreLevel({
    String levelId = 'sort-001',
    int order = 1,
    String difficulty = 'easy',
    int radius = 2,
    int target = 200,
    List<String> colors = const ['red', 'blue'],
    int seed = 1001,
  }) => <String, Object>{
    'schemaVersion': 1,
    'gameId': 'hexa-sort',
    'levelId': levelId,
    'order': order,
    'difficulty': difficulty,
    'board': <String, Object>{'shape': 'hexagon', 'radius': radius},
    'spec': <String, Object>{
      'goal': <String, Object>{'type': 'score', 'target': target},
      'colors': colors,
      'seed': seed,
    },
  };

  static Map<String, Object> validColorsLevel() => <String, Object>{
    'schemaVersion': 1,
    'gameId': 'hexa-sort',
    'levelId': 'sort-008',
    'order': 8,
    'difficulty': 'hard',
    'board': <String, Object>{'shape': 'hexagon', 'radius': 2},
    'spec': <String, Object>{
      'goal': <String, Object>{
        'type': 'colors',
        'required': <String, Object>{'red': 30, 'blue': 30, 'green': 20},
      },
      'colors': <Object>['red', 'blue', 'green', 'yellow'],
      'seed': 1008,
    },
  };

  static Map<String, Object> withField(
    Map<String, Object> base,
    String key,
    Object value,
  ) => <String, Object>{...base, key: value};

  static Map<String, Object> withSpecField(
    Map<String, Object> base,
    String key,
    Object value,
  ) {
    final spec = Map<String, Object>.from(base['spec'] as Map<String, Object>)
      ..[key] = value;
    return <String, Object>{...base, 'spec': spec};
  }

  static List<String> unsortedJsonPair() => [
    jsonEncode(validScoreLevel(levelId: 'sort-001', order: 2)),
    jsonEncode(validScoreLevel(levelId: 'sort-002', order: 1)),
  ];

  static List<String> sameOrderPair() => [
    jsonEncode(validScoreLevel(levelId: 'sort-010', order: 1)),
    jsonEncode(validScoreLevel(levelId: 'sort-002', order: 1)),
  ];

  static List<Map<String, Object>> loadAllBundledSortLevelFiles() {
    final root = File('schemas/level.schema.json').existsSync()
        ? Directory.current
        : Directory('../..');
    final dir = Directory('${root.path}/assets/levels/sort');
    final files =
        dir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    return [
      for (final file in files)
        (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, v as Object),
        ),
    ];
  }
}
