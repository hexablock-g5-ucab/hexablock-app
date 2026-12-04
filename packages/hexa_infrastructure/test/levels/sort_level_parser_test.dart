import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/sort_level_json_mother.dart';
import '../testing_api/sort_levels_loader_testing_api.dart';

void main() {
  group('FR-007 / FR-018 SortLevelParser', () {
    test('should_parse_score_level_json_into_validated_game_setup', () {
      // Arrange
      final api = SortLevelParserTestApi();

      // Act
      api.whenParsing(SortLevelJsonMother.validScoreLevel());

      // Assert
      api.thenParsedSetupMatches(
        levelId: const LevelId('sort-001'),
        seed: 1001,
        boardRadius: 2,
        expectsColorsGoal: false,
      );
    });

    test('should_parse_colors_level_json_into_validated_game_setup', () {
      // Arrange
      final api = SortLevelParserTestApi();

      // Act
      api.whenParsing(SortLevelJsonMother.validColorsLevel());

      // Assert
      api.thenParsedSetupMatches(
        levelId: const LevelId('sort-008'),
        seed: 1008,
        boardRadius: 2,
        expectsColorsGoal: true,
      );
    });

    test('should_parse_all_ten_bundled_sort_levels_into_playable_setups', () {
      // Arrange
      final api = SortLevelParserTestApi();

      // Act
      api.whenParsingAllBundledLevels();

      // Assert
      api.thenAllTenBundledLevelsBuildInitialState();
    });

    final invalidCases = <String, Map<String, Object>>{
      'schemaVersion_is_unsupported': SortLevelJsonMother.withField(
        SortLevelJsonMother.validScoreLevel(),
        'schemaVersion',
        2,
      ),
      'gameId_is_not_hexa_sort': SortLevelJsonMother.withField(
        SortLevelJsonMother.validScoreLevel(),
        'gameId',
        'hexa-lines',
      ),
      'levelId_is_blank': SortLevelJsonMother.withField(
        SortLevelJsonMother.validScoreLevel(),
        'levelId',
        '   ',
      ),
      'order_is_less_than_one': SortLevelJsonMother.withField(
        SortLevelJsonMother.validScoreLevel(),
        'order',
        0,
      ),
      'difficulty_is_invalid': SortLevelJsonMother.withField(
        SortLevelJsonMother.validScoreLevel(),
        'difficulty',
        'extreme',
      ),
      'board_shape_is_not_hexagon': SortLevelJsonMother.withField(
        SortLevelJsonMother.validScoreLevel(),
        'board',
        <String, Object>{'shape': 'custom', 'cells': <Object>[]},
      ),
      'board_radius_is_zero': SortLevelJsonMother.withField(
        SortLevelJsonMother.validScoreLevel(),
        'board',
        <String, Object>{'shape': 'hexagon', 'radius': 0},
      ),
      'spec_seed_is_not_an_integer': SortLevelJsonMother.withSpecField(
        SortLevelJsonMother.validScoreLevel(),
        'seed',
        '1001',
      ),
      'colors_has_duplicate_entries': SortLevelJsonMother.withSpecField(
        SortLevelJsonMother.validScoreLevel(),
        'colors',
        const <Object>['red', 'red', 'blue'],
      ),
      'colors_contains_unknown_color': SortLevelJsonMother.withSpecField(
        SortLevelJsonMother.validScoreLevel(),
        'colors',
        const <Object>['red', 'orange'],
      ),
      'goal_type_is_unknown': SortLevelJsonMother.withSpecField(
        SortLevelJsonMother.validScoreLevel(),
        'goal',
        <String, Object>{'type': 'stars', 'target': 3},
      ),
      'score_goal_target_is_zero': SortLevelJsonMother.withSpecField(
        SortLevelJsonMother.validScoreLevel(),
        'goal',
        <String, Object>{'type': 'score', 'target': 0},
      ),
      'colors_goal_required_is_empty': SortLevelJsonMother.withSpecField(
        SortLevelJsonMother.validScoreLevel(),
        'goal',
        <String, Object>{'type': 'colors', 'required': <String, Object>{}},
      ),
      'colors_goal_count_is_zero': SortLevelJsonMother.withSpecField(
        SortLevelJsonMother.validScoreLevel(),
        'goal',
        <String, Object>{
          'type': 'colors',
          'required': <String, Object>{'red': 0},
        },
      ),
      'colors_goal_uses_color_outside_level_palette':
          SortLevelJsonMother.withSpecField(
            SortLevelJsonMother.validScoreLevel(),
            'goal',
            <String, Object>{
              'type': 'colors',
              'required': <String, Object>{'purple': 10},
            },
          ),
    };

    for (final entry in invalidCases.entries) {
      test('should_return_invalid_input_when_${entry.key}', () {
        // Arrange
        final api = SortLevelParserTestApi();

        // Act
        api.whenParsing(entry.value);

        // Assert
        api.thenFailedWith(FailureKind.invalidInput);
      });
    }
  });
}
