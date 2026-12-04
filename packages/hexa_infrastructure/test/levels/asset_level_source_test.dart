import 'dart:convert';

import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/sort_level_json_mother.dart';
import '../testing_api/sort_levels_loader_testing_api.dart';

void main() {
  group('FR-018 AssetLevelSource', () {
    test('should_return_unsupported_without_calling_loader_when_game_has_no_parser', () async {
      // Arrange
      final api = AssetLevelSourceTestApi()
        ..givenCatalogWithoutParser()
        ..givenLoaderReturning(SortLevelJsonMother.unsortedJsonPair());

      // Act
      await api.whenLoadingLevels(const GameId('hexa-lines'));

      // Assert
      api.thenFailedWith(FailureKind.unsupported).thenLoaderWasNotCalled();
    });

    test(
      'should_sort_parsed_levels_by_order_ascending_when_assets_are_unordered',
      () async {
        // Arrange
        final api = AssetLevelSourceTestApi()
          ..givenCatalogWithSort()
          ..givenLoaderReturning(SortLevelJsonMother.unsortedJsonPair());

        // Act
        await api.whenLoadingLevels(const GameId('hexa-sort'));

        // Assert
        api.thenLoadedLevelIdsInOrder(const ['sort-002', 'sort-001']);
      },
    );

    test(
      'should_tie_break_by_level_id_ascending_when_order_is_equal',
      () async {
        // Arrange
        final api = AssetLevelSourceTestApi()
          ..givenCatalogWithSort()
          ..givenLoaderReturning(SortLevelJsonMother.sameOrderPair());

        // Act
        await api.whenLoadingLevels(const GameId('hexa-sort'));

        // Assert
        api.thenLoadedLevelIdsInOrder(const ['sort-002', 'sort-010']);
      },
    );

    test('should_return_unavailable_when_asset_loader_throws', () async {
      // Arrange
      final api = AssetLevelSourceTestApi()
        ..givenCatalogWithSort()
        ..givenLoaderThrowing();

      // Act
      await api.whenLoadingLevels(const GameId('hexa-sort'));

      // Assert
      api.thenFailedWith(FailureKind.unavailable);
    });

    test('should_return_unavailable_when_asset_list_is_empty', () async {
      // Arrange
      final api = AssetLevelSourceTestApi()
        ..givenCatalogWithSort()
        ..givenLoaderReturning(const <String>[]);

      // Act
      await api.whenLoadingLevels(const GameId('hexa-sort'));

      // Assert
      api.thenFailedWith(FailureKind.unavailable);
    });

    test('should_return_unavailable_when_json_syntax_is_malformed', () async {
      // Arrange
      final api = AssetLevelSourceTestApi()
        ..givenCatalogWithSort()
        ..givenLoaderReturning(const ['{broken json']);

      // Act
      await api.whenLoadingLevels(const GameId('hexa-sort'));

      // Assert
      api.thenFailedWith(FailureKind.unavailable);
    });

    test(
      'should_return_unavailable_when_envelope_contains_top_level_null',
      () async {
        // Arrange
        final invalid = {
          ...SortLevelJsonMother.validScoreLevel(),
          'difficulty': null,
        };
        final api = AssetLevelSourceTestApi()
          ..givenCatalogWithSort()
          ..givenLoaderReturning([jsonEncode(invalid)]);

        // Act
        await api.whenLoadingLevels(const GameId('hexa-sort'));

        // Assert
        api.thenFailedWith(FailureKind.unavailable);
      },
    );

    test(
      'should_fail_whole_list_when_one_asset_fails_parser_validation',
      () async {
        // Arrange
        final badLevel = SortLevelJsonMother.withField(
          SortLevelJsonMother.validScoreLevel(levelId: 'sort-002', order: 2),
          'order',
          0,
        );
        final api = AssetLevelSourceTestApi()
          ..givenCatalogWithSort()
          ..givenLoaderReturning([
            jsonEncode(SortLevelJsonMother.validScoreLevel()),
            jsonEncode(badLevel),
          ]);

        // Act
        await api.whenLoadingLevels(const GameId('hexa-sort'));

        // Assert
        api.thenFailedWith(FailureKind.unavailable);
      },
    );
  });
}
