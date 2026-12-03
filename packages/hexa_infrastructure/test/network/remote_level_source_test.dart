import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import '../mothers/http_status_mother.dart';
import '../mothers/level_envelope_mother.dart';
import '../mothers/server_address_mother.dart';
import '../testing_api/remote_level_source_testing_api.dart';

void main() {
  group('UC-003 · FR-018 Load the levels published on the API', () {
    // BR-003-11
    test('should_get_the_levels_of_the_game_without_a_token', () async {
      // Arrange
      final source = RemoteLevelSourceTestApi()
          .givenSortHasALevelParser()
          .givenTheServerPublishesTwoLevels();

      // Act
      await source.whenTheSortLevelsAreLoaded();

      // Assert
      source
          .thenTheRequestWas('GET', ServerAddressMother.sortLevelsEndpoint())
          .thenNoAuthorizationWasSent();
    });

    // BR-003-11
    test(
      'should_return_a_setup_per_level_in_the_order_the_server_publishes_them',
      () async {
        // Arrange
        final source = RemoteLevelSourceTestApi()
            .givenSortHasALevelParser()
            .givenTheServerPublishesTwoLevels();

        // Act
        await source.whenTheSortLevelsAreLoaded();

        // Assert
        source.thenTheSetupsAre(LevelEnvelopeMother.twoSortSetups());
      },
    );

    // BR-003-11, boundary
    test('should_return_no_levels_when_the_game_has_none_published', () async {
      // Arrange
      final source = RemoteLevelSourceTestApi()
          .givenSortHasALevelParser()
          .givenNoLevelIsPublished();

      // Act
      await source.whenTheSortLevelsAreLoaded();

      // Assert
      source.thenThereAreNoLevels();
    });

    // BR-003-8
    test('should_keep_the_path_prefix_when_loading_levels', () async {
      // Arrange
      final source = RemoteLevelSourceTestApi()
          .givenTheServerAddressHasAPathPrefix()
          .givenSortHasALevelParser()
          .givenTheServerPublishesTwoLevels();

      // Act
      await source.whenTheSortLevelsAreLoaded();

      // Assert
      source.thenTheRequestWas(
        'GET',
        ServerAddressMother.sortLevelsEndpointUnderPrefix(),
      );
    });

    // BR-003-11: no parser, nothing to build
    test('should_report_unsupported_without_contacting_the_server_when_the_game_has_no_level_parser', () async {
      // Arrange
      final source = RemoteLevelSourceTestApi().givenSortHasNoLevelParser();

      // Act
      await source.whenTheSortLevelsAreLoaded();

      // Assert
      source.thenTheFailureIs(FailureKind.unsupported).thenNoRequestWasSent();
    });

    // D3: one level the parser refuses fails the whole list
    test('should_report_unavailable_when_the_parser_refuses_a_level', () async {
      // Arrange
      final source = RemoteLevelSourceTestApi()
          .givenSortHasALevelParser()
          .givenTheParserRefusesTheSecondLevel()
          .givenTheServerPublishesTwoLevels();

      // Act
      await source.whenTheSortLevelsAreLoaded();

      // Assert
      source.thenTheFailureIs(FailureKind.unavailable);
    });

    // D3, D9: one test per broken identity field; the whole list fails
    for (final (condition, levels)
        in LevelEnvelopeMother.listsWithABrokenLevel()) {
      test('should_report_unavailable_when_$condition', () async {
        // Arrange
        final source = RemoteLevelSourceTestApi()
            .givenSortHasALevelParser()
            .givenTheServerAnswersWith(levels);

        // Act
        await source.whenTheSortLevelsAreLoaded();

        // Assert
        source.thenTheFailureIs(FailureKind.unavailable);
      });
    }

    // A8
    test('should_report_unavailable_when_the_levels_are_not_a_list', () async {
      // Arrange
      final source = RemoteLevelSourceTestApi()
          .givenSortHasALevelParser()
          .givenTheServerAnswersWithLevelsThatAreNotAList();

      // Act
      await source.whenTheSortLevelsAreLoaded();

      // Assert
      source.thenTheFailureIs(FailureKind.unavailable);
    });

    // A3, BR-003-5: the API refuses a game without levels with 400
    test(
      'should_report_invalid_input_when_the_server_refuses_the_game',
      () async {
        // Arrange
        final source = RemoteLevelSourceTestApi()
            .givenSortHasALevelParser()
            .givenTheServerAnswersWithAProblem(HttpStatusMother.badRequest());

        // Act
        await source.whenTheSortLevelsAreLoaded();

        // Assert
        source.thenTheFailureIs(FailureKind.invalidInput);
      },
    );

    // A7
    test('should_report_unavailable_when_the_server_fails', () async {
      // Arrange
      final source = RemoteLevelSourceTestApi()
          .givenSortHasALevelParser()
          .givenTheServerAnswersWithAProblem(
            HttpStatusMother.serviceUnavailable(),
          );

      // Act
      await source.whenTheSortLevelsAreLoaded();

      // Assert
      source.thenTheFailureIs(FailureKind.unavailable);
    });
  });
}
