import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

const Set<String> _validTileColors = <String>{
  'red',
  'blue',
  'green',
  'yellow',
  'purple',
};

const Set<String> _allowedEnvelopeKeys = <String>{
  'schemaVersion',
  'version',
  'gameId',
  'levelId',
  'order',
  'difficulty',
  'board',
  'spec',
};

const Map<String, int> _difficultyRank = <String, int>{
  'easy': 1,
  'medium': 2,
  'hard': 3,
};

Directory _resolveRepoRoot() {
  if (File('schemas/level.schema.json').existsSync()) {
    return Directory.current;
  }
  return Directory('../..');
}

List<File> _loadSortedLevelFiles(Directory repoRoot) {
  final dir = Directory('${repoRoot.path}/assets/levels/sort');
  return dir
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.json'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
}

Map<String, dynamic> _decodeJsonObject(File file) {
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

bool _isValidBoard(Map<String, dynamic> board) {
  if (board['shape'] == 'hexagon') {
    final radius = board['radius'];
    return board.keys.length == 2 && radius is int && radius >= 1;
  }
  if (board['shape'] == 'custom') {
    final cells = board['cells'];
    return board.keys.length == 2 &&
        cells is List<dynamic> &&
        cells.isNotEmpty &&
        cells.every(
          (cell) =>
              cell is List<dynamic> &&
              cell.length == 2 &&
              cell[0] is int &&
              cell[1] is int,
        );
  }
  return false;
}

bool _isValidSortLevel(
  Map<String, dynamic> level,
  RegExp idPattern,
  Set<String> allowedDifficulties,
) {
  if (!level.keys.every(_allowedEnvelopeKeys.contains) ||
      level['schemaVersion'] != 1 ||
      level['gameId'] != 'hexa-sort' ||
      level['levelId'] is! String ||
      !idPattern.hasMatch(level['levelId'] as String) ||
      level['order'] is! int ||
      (level['order'] as int) < 1 ||
      !allowedDifficulties.contains(level['difficulty'])) {
    return false;
  }
  final board = level['board'];
  if (board is! Map<String, dynamic> || !_isValidBoard(board)) {
    return false;
  }
  final spec = level['spec'];
  if (spec is! Map<String, dynamic> ||
      spec.keys.toSet().length != 3 ||
      !spec.keys.toSet().containsAll(<String>{'goal', 'colors', 'seed'}) ||
      spec['seed'] is! int) {
    return false;
  }
  final rawColors = spec['colors'];
  if (rawColors is! List<dynamic> || rawColors.any((c) => c is! String)) {
    return false;
  }
  final colors = rawColors.cast<String>();
  if (colors.length < 2 ||
      colors.toSet().length != colors.length ||
      !colors.every(_validTileColors.contains)) {
    return false;
  }
  final goal = spec['goal'];
  if (goal is! Map<String, dynamic>) {
    return false;
  }
  if (goal['type'] == 'score') {
    final target = goal['target'];
    return goal.keys.length == 2 && target is int && target >= 1;
  }
  if (goal['type'] == 'colors') {
    final req = goal['required'];
    return goal.keys.length == 2 &&
        req is Map<String, dynamic> &&
        req.isNotEmpty &&
        req.entries.every(
          (e) =>
              colors.contains(e.key) && e.value is int && (e.value as int) >= 1,
        );
  }
  return false;
}

void main() {
  group('FR-007 / FR-018 · Hexa Sort level schema and catalog', () {
    test('should_align_level_schema_with_v6_3_and_exclude_retired_fields_when_read', () {
      // Arrange
      final repoRoot = _resolveRepoRoot();
      final schemaFile = File('${repoRoot.path}/schemas/level.schema.json');

      // Act
      final rawText = schemaFile.readAsStringSync();
      final schema = jsonDecode(rawText) as Map<String, dynamic>;
      final properties = schema['properties'] as Map<String, dynamic>;
      final defs = schema[r'$defs'] as Map<String, dynamic>;
      final scoreGoal = defs['scoreGoal'] as Map<String, dynamic>;
      final colorsGoal = defs['colorsGoal'] as Map<String, dynamic>;

      // Assert
      expect((properties['schemaVersion'] as Map<String, dynamic>)['const'], 1);
      expect(
        (properties['gameId'] as Map<String, dynamic>)['enum'],
        equals(<String>['hexa-sort']),
      );
      expect(
        (properties['levelId'] as Map<String, dynamic>)['pattern'],
        '^sort-[0-9]{3}\$',
      );
      expect(scoreGoal['additionalProperties'], isFalse);
      expect(colorsGoal['additionalProperties'], isFalse);
      expect(
        RegExp(r'hexa-fit|stars|"goals"').hasMatch(rawText),
        isFalse,
        reason: 'Retired Hexa Fit and stars fields must not appear in schema',
      );
    });

    test('should_provide_at_least_ten_ordered_sort_levels_without_retired_fit_directory_when_scanned', () {
      // Arrange
      final repoRoot = _resolveRepoRoot();
      final fitDir = Directory('${repoRoot.path}/assets/levels/fit');

      // Act
      final levelFiles = _loadSortedLevelFiles(repoRoot);
      final fileStems = <String>[];
      final levelIds = <String>[];
      final orders = <int>[];
      final seeds = <int>{};
      for (final file in levelFiles) {
        final level = _decodeJsonObject(file);
        fileStems.add(file.uri.pathSegments.last.replaceAll('.json', ''));
        levelIds.add(level['levelId'] as String);
        orders.add(level['order'] as int);
        seeds.add((level['spec'] as Map<String, dynamic>)['seed'] as int);
      }

      // Assert
      expect(fitDir.existsSync(), isFalse);
      expect(levelFiles.length, greaterThanOrEqualTo(10));
      expect(levelIds, equals(fileStems));
      expect(
        orders,
        orderedEquals(List<int>.generate(levelFiles.length, (i) => i + 1)),
      );
      expect(seeds.length, equals(levelFiles.length));
    });

    test('should_satisfy_envelope_board_and_sort_spec_constraints_when_validating_every_level', () {
      // Arrange
      final repoRoot = _resolveRepoRoot();
      final schema = _decodeJsonObject(
        File('${repoRoot.path}/schemas/level.schema.json'),
      );
      final properties = schema['properties'] as Map<String, dynamic>;
      final idPattern = RegExp(
        (properties['levelId'] as Map<String, dynamic>)['pattern'] as String,
      );
      final allowedDifficulties =
          ((properties['difficulty'] as Map<String, dynamic>)['enum']
                  as List<dynamic>)
              .cast<String>()
              .toSet();
      final levelFiles = _loadSortedLevelFiles(repoRoot);

      // Act
      final invalidFiles = <String>[];
      for (final file in levelFiles) {
        final level = _decodeJsonObject(file);
        if (!_isValidSortLevel(level, idPattern, allowedDifficulties)) {
          invalidFiles.add(file.uri.pathSegments.last);
        }
      }

      // Assert
      expect(invalidFiles, isEmpty);
    });

    test('should_progress_difficulty_and_cover_both_score_and_color_goals_when_ordered', () {
      // Arrange
      final repoRoot = _resolveRepoRoot();
      final levelFiles = _loadSortedLevelFiles(repoRoot);

      // Act
      final difficultyRanks = <int>[];
      final scoreTargets = <int>[];
      final colorGoalTotals = <int>[];
      for (final file in levelFiles) {
        final level = _decodeJsonObject(file);
        difficultyRanks.add(_difficultyRank[level['difficulty'] as String]!);
        final goal =
            (level['spec'] as Map<String, dynamic>)['goal']
                as Map<String, dynamic>;
        if (goal['type'] == 'score') {
          scoreTargets.add(goal['target'] as int);
        } else {
          final required = goal['required'] as Map<String, dynamic>;
          colorGoalTotals.add(
            required.values.cast<int>().reduce((a, b) => a + b),
          );
        }
      }
      final sortedRanks = List<int>.from(difficultyRanks)..sort();
      final sortedColorTotals = List<int>.from(colorGoalTotals)..sort();

      // Assert
      expect(difficultyRanks, orderedEquals(sortedRanks));
      expect(scoreTargets, isNotEmpty);
      expect(colorGoalTotals, isNotEmpty);
      for (var i = 1; i < scoreTargets.length; i++) {
        expect(scoreTargets[i], greaterThan(scoreTargets[i - 1]));
      }
      expect(colorGoalTotals, orderedEquals(sortedColorTotals));
    });
  });
}
