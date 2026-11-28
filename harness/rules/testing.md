---
name: testing
type: rules
---

# Testing Rules

The single source of the testing rules, for humans and agents.

## Four pillars of a good test

From Khorikov, _Unit Testing Principles, Practices and Patterns_, ch. 2-4:

1. **Protection against regressions:** it fails when behaviour breaks.
2. **Resistance to refactoring:** it keeps passing while behaviour is unchanged. A test that fails after a refactoring that kept behaviour is a false positive and a defect of the test.
3. **Fast feedback:** it runs fast enough to be run all the time.
4. **Maintainability:** it is easy to read and cheap to change.

## What to test

- Test observable behaviour (the "what"), never implementation (the "how"): no test per method, no assertions on private members or on the order of internal calls.
- A use case has one public method, so its tests are its main flow, alternative flows and business rules.
- Domain objects are tested through their public behaviour.

## Shape of a test

- Given / When / Then, written as the `// Arrange`, `// Act` and `// Assert` comments.
- Exactly one action per test. Success and error are separate tests.
- Expectations only in Assert.

## Names

- `group('UC-xxx <title>', ...)` and `test('should_<business outcome>_when_<business condition>', ...)`, in business language that a non-programmer can read.
- A comment maps each test to its flow or rule id (`A1`, `BR-001-1`...).

## Testing API

From Robert C. Martin, _Clean Architecture_, ch. 28, "The Test Boundary":

- Tests never construct use cases, policies or fakes directly. They go through `test/testing_api/<feature>_testing_api.dart` in each package.
- It is a fluent builder: `given*` and `with*` methods return the builder, and a `when*` method runs the action and returns the outcome.
- Test data comes from Object Mothers or builders in the same folder.
- When a constructor or signature changes, only the Testing API changes.

Example for Hexa Merge, based on [UC-001](../../docs/specs/use-cases/UC-001-hexa-merge-slide.md) (imports omitted). The engine is not merged yet, so the names are illustrative:

```dart
// packages/hexa_engine/test/testing_api/merge_testing_api.dart
MergeScenario givenMergeGame() => MergeScenario();

class MergeScenario {
  final _tiles = <HexCoord, int>{};

  MergeScenario withTiles(Map<HexCoord, int> tiles) {
    _tiles.addAll(tiles);
    return this;
  }

  SlideOutcome whenSliding(HexDirection direction) {
    final engine = aMergeEngine(tiles: _tiles, seed: 42);
    final turn = engine.play(Slide(direction));
    return SlideOutcome.of(turn, engine.score);
  }
}

// packages/hexa_engine/test/merge_slide_test.dart
void main() {
  group('UC-001 Slide the Hexa Merge board', () {
    // BR-001-1
    test('should_merge_a_tile_only_once_when_the_result_meets_its_equal', () {
      // Arrange
      final game = givenMergeGame().withTiles({
        HexCoord(0, 0): 2,
        HexCoord(1, 0): 2,
        HexCoord(2, 0): 4,
      });

      // Act
      final outcome = game.whenSliding(HexDirection.east);

      // Assert
      expect(outcome.slidTiles, {HexCoord(1, 0): 4, HexCoord(2, 0): 4});
      expect(outcome.score, 4);
    });
  });
}
```

`aMergeEngine` is the Object Mother. `slidTiles` is the board without the newly spawned tile. Mapping a swipe to a `HexDirection` belongs to `app/`, so this engine test does not check it.

## Speed and isolation

- Unit tests use in-memory fakes for every port, fixed seeds and a fixed clock: no network, real time or device.
- Engine and application tests run with `dart test`. Flutter is used only in `app/`.
- SQLite, HTTP and audio are covered only by adapter integration tests, and only where the risk justifies it.

## Assertions

In order of preference:

1. **Output-based:** assert on what the action returns.
2. **State-based:** query the fake through its public queries, exposed by the Testing API.
3. **Interaction-based:** only for out-of-process side effects that are the behaviour itself.

## Flow (TDD, recommended)

1. The `test-writer` agent writes the tests from the approved use case.
2. Run them and see them fail (red) for the expected reason: missing behaviour, not a typo or a broken fixture. If the behaviour already exists, break the rule by hand to see its test fail, then restore the code.
3. The `implementer` agent makes them pass (green).
4. Refactor with the tests green.

**Regressions:** every bug fix starts with a test that reproduces it.

**Mutation check:** before opening a PR, break each business rule by hand, run the tests, record in the PR how many failed, and restore the code. A rule that can be broken with no failing test is not covered.

## Widget tests

- Keep them few.
- Find widgets by `Key`, never by visible text: FR-014 adds English, so the text changes with the language.
- Expectations only in Assert.
- Golden or device checks only where the risk justifies it. The device or emulator observation required by [AGENTS.md](../../AGENTS.md#verification) still applies.

## Existing tests

Tests that predate these rules will be migrated to the Testing API in a follow-up PR.
