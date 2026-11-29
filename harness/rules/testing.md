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
- Domain-service tests and application-service tests go in separate suites: `hexa_engine` holds the first, `hexa_application` the second.

## Shape of a test

- Given / When / Then, written as the `// Arrange`, `// Act` and `// Assert` comments.
- Exactly one action per test. Success and error are separate tests.
- Assert is made of `then*` calls on the Testing API.

## Names

- `group('UC-xxx <title>', ...)` and `test('should_<business outcome>_when_<business condition>', ...)`, in business language that a non-programmer can read.
- A comment maps each test to its flow or rule id (`A1`, `BR-001-1`...).

## Three layers

Each layer has one responsibility:

| Layer         | Responsibility    | Form                                                                               |
| ------------- | ----------------- | ---------------------------------------------------------------------------------- |
| Clean test    | The specification | `test/<behaviour>_test.dart`, a test that reads as given, when, then               |
| Testing API   | The scenario      | A class `XTestApi` in `test/testing_api/x_testing_api.dart`; methods return itself |
| Object Mother | The data          | A class `XMother` in `test/mothers/x_mother.dart`; static methods                  |

These folders sit inside each package that has the tests.

### Testing API

From Robert C. Martin, _Clean Architecture_, ch. 28, "The Test Boundary":

- Tests never construct use cases, policies or fakes directly. They go through the Testing API.
- `given*` methods configure the scenario, `when*` methods run the system under test and `then*` methods hold the assertions (`expect`).
- So a unit test contains no `expect`, no mock and no constructor call, except the `XTestApi()` that starts the scenario.
- `given*` and `then*` return `this`. A synchronous `when*` returns `this`; an async one returns `Future<XTestApi>`.
- A `when*` that can fail keeps the expected failure (a `Failure` result, a rejection event or a specific exception), and a `then*` asserts on it. It never uses a bare `catch`, so the `UnimplementedError` of a stub still turns the test red.
- When a constructor or signature changes, only the Testing API and the Mothers change.

A `then*` cannot be chained on a `Future`, so await the chain first:

```dart
final api = await XTestApi().givenSomething().whenSomethingHappens();
api.thenTheOutcomeIsVisible();
```

### Object Mother

- It encapsulates every constructor call and every literal of test data.
- It creates only aggregate roots and value objects, never an entity that lives inside an aggregate.
- It always returns data the domain accepts, with one exception: a clearly named method may return invalid request input, such as an invalid level spec for an error test. It never returns an invalid domain object.
- Stored data and use-case input come from separate Mother methods. Never derive one from the other, for example with `copyWith`.

### Example: Hexa Merge

Based on [UC-001](../../docs/specs/use-cases/UC-001-hexa-merge-slide.md), with seed 42 (imports omitted).

**This example does not compile in the repository yet.** The Merge variant is not written: `MergeTile`, `Slide`, `MergeState` and `HexaMergeFactory` are names from the v6.3 model, and their constructors are assumed. `GameEngine`, `GameSetup`, `HexBoard`, `HexCoord`, `HexDirection`, `HexagonShape` and `SeededRandom` exist only on the unmerged `feat/core` branch ([PR #13](https://github.com/hexablock-g5-ucab/hexablock-app/pull/13)).

```dart
// packages/hexa_engine/test/mothers/game_setup_mother.dart
class GameSetupMother {
  static GameSetup seededMerge() => GameSetup(seed: 42, boardRadius: 2);
}

// packages/hexa_engine/test/mothers/merge_state_mother.dart
class MergeStateMother {
  /// The row 2, 2, 4 from the centre to the east edge of an empty board.
  static MergeState rowOfTwoTwoFour() => MergeState(
    board: HexBoard<MergeTile>(HexagonShape(2), {
      const HexCoord(0, 0): const MergeTile(2),
      const HexCoord(1, 0): const MergeTile(2),
      const HexCoord(2, 0): const MergeTile(4),
    }),
    random: SeededRandom(42),
    target: 2048,
  );
}

// packages/hexa_engine/test/testing_api/merge_testing_api.dart
class MergeTestApi {
  late final GameEngine<MergeTile, Slide, MergeState> _engine;

  MergeTestApi givenARowOfTwoTwoFour() {
    final factory = HexaMergeFactory();
    final setup = GameSetupMother.seededMerge();
    _engine = GameEngine(
      rules: factory.createRules(setup, factory.createPieceSource(setup)),
      scoring: factory.createScoring(setup),
      initialState: MergeStateMother.rowOfTwoTwoFour(),
    );
    return this;
  }

  MergeTestApi whenThePlayerSlidesEast() {
    _engine.play(const Slide(HexDirection.east));
    return this;
  }

  MergeTestApi thenTheRowEndsInTwoFours() {
    expect(_tileAt(const HexCoord(1, 0)), 4);
    expect(_tileAt(const HexCoord(2, 0)), 4);
    return this;
  }

  MergeTestApi thenTheBoardHoldsTiles(int tileCount) {
    expect(_tileCount, tileCount);
    return this;
  }

  MergeTestApi thenTheScoreIs(int score) {
    expect(_engine.score.value, score);
    return this;
  }

  int? _tileAt(HexCoord coord) => _engine.state.board[coord]?.value;

  int get _tileCount => _engine.state.board.occupiedCoords.length;
}

// packages/hexa_engine/test/merge_slide_test.dart
void main() {
  group('UC-001 Slide the Hexa Merge board', () {
    // BR-001-1
    test('should_merge_a_tile_only_once_when_the_result_meets_its_equal', () {
      // Arrange
      final game = MergeTestApi().givenARowOfTwoTwoFour();

      // Act
      game.whenThePlayerSlidesEast();

      // Assert
      game
          .thenTheRowEndsInTwoFours()
          .thenTheBoardHoldsTiles(3)
          .thenTheScoreIs(4);
    });
  });
}
```

The test asserts only what a player can observe: the two cells of the row, three tiles (the two fours and the new tile) and the score. It does not say where the new tile lands. Mapping a swipe to a `HexDirection` belongs to `app/`, so this engine test does not check it.

## Test doubles and isolation

- Unit tests never connect to a database or the network, and never use a real device. They use a fixed clock and fixed seeds.
- End-to-end and adapter integration tests are the exception, covering SQLite, HTTP and audio only where the risk justifies it. This exception is still to be confirmed with the professor.
- **Repositories:** in-memory fakes, checked by their state.
- **Mocks:** for out-of-process dependencies whose call is the behaviour, such as an external API or the audio output. They live in the Testing API.
- To verify that a call did not happen, check that no call at all was made, never that it was made zero times with particular arguments.
- **Mock library (proposal):** `mocktail`. It is a new dev dependency, so it is not added to any `pubspec.yaml` until the team agrees. Until then, write the mock by hand and record its calls.
- Each PR that uses mocks or fakes says in its description which ones and why.

## Assertions

In order of preference:

1. **Output-based:** assert on what the action returns.
2. **State-based:** a `then*` method queries the system or a fake through its public queries.
3. **Interaction-based:** only for out-of-process side effects that are the behaviour itself.

## Flow (TDD)

Required for new or changed use-case behaviour. It starts once the use case is `Approved` and a human has approved the list of files and tests, and before any product code:

1. The `test-writer` agent writes the tests from the approved use case. It writes only under `test/`, never product code in `lib/`.
2. Run them, see them fail (red) and record the run: not a typo or a broken fixture. When the class under test does not exist yet, this first red is a compile or import failure.
3. In that case, the `implementer` agent first adds a stub that throws `UnimplementedError`, runs the tests again and records the behavioural failure.
4. The `implementer` agent writes the real implementation and makes the tests pass (green).
5. Refactor with the tests green.

**Existing behaviour:** when the behaviour already exists, break the rule by hand to see its test fail, then restore the code.

**Regressions:** every bug fix starts with a test that reproduces it.

**Mutation check:** before opening a PR, break each business rule by hand, run the tests, record in the PR how many failed, and restore the code. A rule that can be broken with no failing test is not covered.

## Running the tests

From the workspace root, run `dart test` in every package under `packages/` that has a `test/` folder, then `flutter test` in `app/`. Both versions stop with an error at the first failing suite.

sh (Git Bash, macOS, Linux):

```sh
(set -e
  for pkg in packages/*/; do [ ! -d "$pkg/test" ] || (cd "$pkg" && dart test); done
  cd app && flutter test)
```

PowerShell (Windows):

```powershell
& {
  foreach ($pkg in Get-ChildItem packages -Directory) {
    if (-not (Test-Path (Join-Path $pkg.FullName 'test'))) { continue }
    Push-Location $pkg.FullName
    try { dart test } finally { Pop-Location }
    if ($LASTEXITCODE -ne 0) { throw "dart test failed in $($pkg.Name)" }
  }
  Push-Location app
  try { flutter test } finally { Pop-Location }
  if ($LASTEXITCODE -ne 0) { throw 'flutter test failed in app' }
}
```

Flutter is used only in `app/`. `hexa_infrastructure` has no `test/` folder yet; the loop runs it as soon as it has one.

## Widget tests

- Keep them few.
- Find widgets by `Key`, never by visible text: FR-014 adds English, so the text changes with the language.
- Expectations only in Assert.
- Golden or device checks only where the risk justifies it. The device or emulator observation required by [AGENTS.md](../../AGENTS.md#verification) still applies.

## Existing tests

Tests that predate these rules will be migrated to the Testing API in a follow-up PR.
