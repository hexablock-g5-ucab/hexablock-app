# HexaBlock Suite · mobile game

![Client CI](https://github.com/hexablock-g5-ucab/hexablock-app/actions/workflows/ci.yml/badge.svg)
![Test suites](https://img.shields.io/badge/tests-engine%20%7C%20application%20%7C%20infra%20%7C%20widget-blue)
![License](https://img.shields.io/badge/license-MIT-green)

HexaBlock Suite is a Flutter / Dart 3 puzzle application built on **one generic hexagonal board and turn engine**. **Hexa Lines** clears rows across three axial directions, **Hexa Sort** transfers coloured chips between adjacent stacks across level goals, and **Hexa Merge** slides and fuses powers-of-two tiles in six directions with one-move deterministic undo.

**Development status.** All three assessed variants (**Hexa Lines**, **Hexa Sort** and **Hexa Merge**) are playable from the Home game selector. Local records and completed Sort levels persist in Drift/SQLite; player accounts (JWT in the device keystore), cross-device progress sync, the pending-score outbox (both synced and then cleared from the device on sign out, so the next account inherits nothing), global and per-level leaderboards, and the 10-level Sort catalogue (downloaded from the API with bundled offline fallback) are integrated end to end. Background music, event sound effects with mute, and live Spanish/English localization work across the suite. *(Per the recorded 2026-11-20 scope amendment, Hexa Fit was removed from assessment.)* [Assessment scope](docs/specs/requirements.md) · [Game rules](docs/RULES.md) · [REST API](https://github.com/hexablock-g5-ucab/hexablock-api)

## Screenshots

**Version 1.0.2** adds light and dark themes. Tap the sun or moon on Home to switch during a session. The board keeps its full width on short screens. Scroll down to reach the tray when needed.

| Home & game selector | Hexa Lines | Hexa Sort (10 levels) | Hexa Merge (1-move undo) |
| :---: | :---: | :---: | :---: |
| ![Home game selector](docs/screenshots/home-en.png) | ![Hexa Lines gameplay](docs/screenshots/lines-gameplay.png) | ![Hexa Sort gameplay](docs/screenshots/sort-gameplay.png) | ![Hexa Merge gameplay](docs/screenshots/merge-gameplay.png) |

| Home in Spanish | Sort level path | Signed-in account | Audio and language |
| :---: | :---: | :---: | :---: |
| ![Light theme with the three games](docs/screenshots/home-es.png) | ![Stars mark completed levels along the Sort path](docs/screenshots/sort-levels.png) | ![Signed-in profile with a shortcut to Settings](docs/screenshots/account.png) | ![Mute switch and language options](docs/screenshots/settings.png) |

Flutter rendered these screens at 390 × 844 logical pixels using a simulated session and sample progress. Each star marks one completed level. The ring next to a goal shows progress during play.

## Getting started

To play on Android, download `app-release.apk` from the [GitHub releases page](https://github.com/hexablock-g5-ucab/hexablock-app/releases/latest) and install it on a device.

For release candidates, tags containing `-rc.` produce **HexaBlock Preview** (`com.ucab.hexablock.preview`). It can coexist with the stable app and keeps separate local data. To test this checkout locally, set `HEXABLOCK_PREVIEW=true` in the build environment before running Flutter.

To run from source, install Flutter stable with Dart 3.14 or a compatible later Dart 3 release, the Android SDK and the NDK version requested by Gradle. Start an emulator or connect a device with USB debugging enabled. Run `flutter doctor` to check the toolchain. Node.js and npm are used to install the repository's Git hooks.

```sh
git clone https://github.com/hexablock-g5-ucab/hexablock-app.git
cd hexablock-app
npm ci
flutter pub get
cd app
flutter devices
flutter run -d DEVICE_ID
```

Replace `DEVICE_ID` with the Android device ID reported by `flutter devices`. By default the app connects to the deployed API and falls back to the 10 bundled Sort levels when offline. Pass `--dart-define=API_BASE_URL=<url>` to target another server. See [app/README.md](app/README.md#api-address).

### Verify a score on the Android release

1. Register a test account and sign in. Finish a Lines match or complete a Sort level.
2. Open the leaderboard again or query the public API for the same game and level. For Sort's first level, use [the sort-001 leaderboard](https://hexablock-api-production.up.railway.app/games/hexa-sort/leaderboard?levelId=sort-001).
3. To check the offline flow, finish another match while disconnected. Restore connectivity, background and resume the app, then query the leaderboard again. The leaderboard shows each player's best entry, so a lower score can be stored without changing their rank.

## Architecture

The workspace follows Robert C. Martin's four-layer **Clean Architecture** with strict inward dependencies:

1. **Entities / Domain (`packages/hexa_engine`):** pure Dart axial geometry, immutable `HexBoard<TCell>`, `GameEngine` / `UndoableGameEngine`, seeded `SplitMix64` RNG, variant rules, scoring policies and progress models. Zero framework dependencies ([architecture_test.dart](packages/hexa_engine/test/architecture_test.dart)).
2. **Use Cases / Application (`packages/hexa_application`):** `GameSession` lifecycle state machine, `GameCatalog`, 14 business use cases, typed `Result<O, AppFailure>` outcomes, inward ports and the `LoggingUseCase` aspect. Depends only on `hexa_engine` ([architecture_test.dart](packages/hexa_application/test/architecture_test.dart)).
3. **Interface Adapters (`packages/hexa_infrastructure` & `app/lib/presentation/`, `app/lib/features/`):** Drift repositories, `DioApiGateway`, `ProblemJsonMapper`, `RemoteLevelSource` / `AssetLevelSource` / `FallbackLevelSource`, `SortLevelParser`, `AudioManager`, `GameViewModel`, `GameServiceFacade` and per-variant `IGameUiModule` + `CellRenderer<TCell>` + `IMoveInput<TMove>` ([architecture_test.dart](packages/hexa_infrastructure/test/architecture_test.dart), [presentation_architecture_test.dart](app/test/presentation_architecture_test.dart)).
4. **Frameworks & Drivers (`app/lib/platform/`, `app/lib/composition/`):** Flutter widgets, SQLite file executor, `KeystoreSecretStorage` (`flutter_secure_storage`), `FlutterSoundPlayer` (`audioplayers`), `FlutterLevelAssetLoader`, and the [SuiteComposition](app/lib/composition/suite_composition.dart) / [AppProviders](app/lib/composition/app_providers.dart) composition root.

![Clean Architecture layers and inward dependencies](docs/diagrams/clean-architecture.png)

**Layer colors.** Blue for frameworks and drivers, green for interface adapters, purple for application, and yellow for the domain.

[Editable source](docs/diagrams/clean-architecture.mmd)

## Generic engine & extensibility

Import `package:hexa_engine/hexa_engine.dart` for axial coordinates (`q, r, s = -q - r`), hexagonal shapes and the immutable board. A radius-four board (Lines) has 61 playable cells across 27 axial lines; radius-two boards (Sort and Merge) have 19 cells. Positive rotation steps turn 60° clockwise in the pointy-top layout, and board rings are clipped at the edge.

| Variant | `TCell` | `TMove` | `TState` | `IPieceSource<TPiece>` produces | Engine & progress |
| --- | --- | --- | --- | --- | --- |
| **Hexa Lines** | [TileColor](packages/hexa_engine/lib/src/pieces/tile_color.dart) | [PlacePiece](packages/hexa_engine/lib/src/variants/lines/hexa_lines_rules.dart) | [LinesState](packages/hexa_engine/lib/src/variants/lines/hexa_lines_rules.dart) | `Piece<TileColor>` ([PolyhexCatalog](packages/hexa_engine/lib/src/variants/lines/lines_setup.dart)) | `GameEngine` · [HighScoreProgress](packages/hexa_engine/lib/src/progress/high_score_progress.dart) |
| **Hexa Sort** | [ColorStack](packages/hexa_engine/lib/src/variants/sort/color_stack.dart) | [PlaceStack](packages/hexa_engine/lib/src/variants/sort/hexa_sort_rules.dart) | [SortState](packages/hexa_engine/lib/src/variants/sort/hexa_sort_rules.dart) | `ColorStack` ([SortStackSource](packages/hexa_engine/lib/src/variants/sort/hexa_sort_rules.dart)) | `GameEngine` · [LevelProgress](packages/hexa_engine/lib/src/progress/level_progress.dart) |
| **Hexa Merge** | [MergeTile](packages/hexa_engine/lib/src/variants/merge/merge_tile.dart) | [Slide](packages/hexa_engine/lib/src/variants/merge/hexa_merge_rules.dart) | [MergeState](packages/hexa_engine/lib/src/variants/merge/hexa_merge_rules.dart) | `MergeTile` ([TileSpawner](packages/hexa_engine/lib/src/variants/merge/merge_spawner.dart)) | [UndoableGameEngine](packages/hexa_engine/lib/src/core/undoable_game_engine.dart) (`capacity: 1`) · `HighScoreProgress` |

### Bounded generics rationale

- **`TCell extends Object`** ([HexBoard](packages/hexa_engine/lib/src/board/hex_board.dart), [Piece](packages/hexa_engine/lib/src/pieces/piece.dart), [GameEngine](packages/hexa_engine/lib/src/core/game_engine.dart)): an unoccupied cell is represented by an absent map key, never by storing `null` inside `TCell`, making `board[coord]` unambiguously `null` only when free.
- **`TState extends GameState<TCell>`** ([IGameRules](packages/hexa_engine/lib/src/core/game_rules.dart), [GameEngine](packages/hexa_engine/lib/src/core/game_engine.dart), [GameSession](packages/hexa_application/lib/src/session/game_session.dart)): guarantees that the shared engine and session always read an immutable `HexBoard<TCell>` and reproducible `IRandom` cursor without knowing variant fields (`tray`, `streak`, `goal`, `maxTile`).
- **`TPiece` on `GameVariantFactory<TCell, TMove, TState, TPiece>`** ([variant_factory.dart](packages/hexa_engine/lib/src/core/variant_factory.dart)): decouples what a source deals (`Piece<TileColor>` in Lines) from what a single board cell stores (`TileColor`), while tying each factory's `IPieceSource<TPiece>` to its rules at compile time.
- **`T extends Mergeable<T>`** ([SlideMergeResolver](packages/hexa_engine/lib/src/core/mergeable.dart)): placed **only** on the slide-collision resolver rather than on `HexBoard<TCell>`, so Lines and Sort cells never implement unused fusion methods (ISP).

For a fourth variant such as Hexa Fill, implement typed rules and a factory, then register the variant's game and UI module in [SuiteComposition](app/lib/composition/suite_composition.dart). To expose Fill on the leaderboard or give it downloadable levels, wire the corresponding selector and API registration. See the step-by-step [extensibility guide](docs/EXTENSIBILITY.md).

![Variant extension diagram](docs/diagrams/extensibility.png)

[Editable source](docs/diagrams/extensibility.mmd) · [Variant rules & scoring criteria](docs/RULES.md) · [Lines UC-002](docs/specs/use-cases/UC-002-lines-placement.md) · [Merge UC-001](docs/specs/use-cases/UC-001-hexa-merge-slide.md)

## Class model

The four-layer design covers 198 classes and 446 relationships. Yellow identifies domain classes, purple application, green interfaces and blue infrastructure.

[![Complete layered class diagram. Open the vector PDF](docs/diagrams/class-diagram-app-preview.png)](docs/diagrams/class-diagram-app.pdf)

**[Open the complete class diagram (PDF)](docs/diagrams/class-diagram-app.pdf)** · [Interactive HTML](docs/diagrams/class-diagram-app.html) · [Model guide](docs/diagrams/README.md)

### Follow a match through the model

1. **Start.** [StartGameUseCase](packages/hexa_application/lib/src/use_cases/gameplay_use_cases.dart) finds the registered `GameModule` in `GameCatalog`. For Lines, the module asks `HexaLinesFactory` for rules, scoring and initial state, constructs `GameEngine` and wraps it in `GameSession`. The use case starts the session.
2. **Play.** The UI converts a gesture into a typed move. `GameViewModel` calls `GameServiceFacade`, which invokes `ApplyMoveUseCase`. `GameSession` checks whether its current state permits play. `GameEngine` asks the supplied rules to validate and resolve the move, then calculates points through `IScoringPolicy`. A rejected move leaves the previous state and score intact.
3. **Finish.** [SaveProgressUseCase](packages/hexa_application/lib/src/use_cases/progress_and_levels_use_cases.dart) updates local progress when it changes and queues the finished score. In Lines, `LoadProgressUseCase` reads the saved record for Home. [SyncLeaderboardUseCase](packages/hexa_application/lib/src/use_cases/account_sync_and_leaderboard_use_cases.dart) sends queued scores separately from the account progress sync.

## Design patterns, SOLID and AOP

### Design patterns (GoF)

| Category | Pattern | Implementation | Role in HexaBlock Suite |
| --- | --- | --- | --- |
| Creational | **Abstract Factory** *(mandatory)* | [GameVariantFactory](packages/hexa_engine/lib/src/core/variant_factory.dart) → [HexaLinesFactory](packages/hexa_engine/lib/src/variants/lines/lines_setup.dart), [HexaSortFactory](packages/hexa_engine/lib/src/variants/sort/sort_setup.dart), [HexaMergeFactory](packages/hexa_engine/lib/src/variants/merge/merge_setup.dart) | Produces a coherent family of board shape, piece source, rules, scoring policy, progress model and initial state per variant |
| Creational | **Builder** | [ILevelBuilder](packages/hexa_engine/lib/src/core/level_builder.dart) → [SortLevelBuilder](packages/hexa_engine/lib/src/variants/sort/sort_setup.dart) (directed by [SortLevelParser](packages/hexa_infrastructure/lib/src/levels/sort_level_parser.dart)) | Assembles and validates `GameSetup` instances step by step (radius, palette, seed and `ScoreGoal` / `ColorsClearedGoal`) from JSON envelopes |
| Creational | **Prototype** | [IRandom.copy](packages/hexa_engine/lib/src/core/random.dart) | Creates an independent generator at the same position so a turn can draw random values while preserving the generator in the previous snapshot |
| Structural | **Decorator** | [LinesStreakBonus](packages/hexa_engine/lib/src/variants/lines/lines_setup.dart) (`IScoringPolicy`), [LoggingUseCase](packages/hexa_application/lib/src/aspects/logging_use_case.dart) (`UseCase`), [FallbackLevelSource](packages/hexa_infrastructure/lib/src/levels/fallback_level_source.dart) (`ILevelSource`) | Layers streak multipliers onto base combo scoring, cross-cutting telemetry onto use cases, and offline bundled fallback onto remote levels |
| Structural | **Adapter** | [DioApiGateway](packages/hexa_infrastructure/lib/src/network/dio_api_gateway.dart), [DriftProgressRepository](packages/hexa_infrastructure/lib/src/persistence/drift_progress_repository.dart), [DriftScoreQueue](packages/hexa_infrastructure/lib/src/persistence/drift_score_queue.dart), [KeystoreSecretStorage](app/lib/platform/keystore_secret_storage.dart), [FlutterSoundPlayer](app/lib/platform/flutter_sound_player.dart), [FlutterLevelAssetLoader](app/lib/platform/flutter_level_asset_loader.dart) | Wraps Dio, Drift/SQLite, Android Keystore, `audioplayers` and Flutter's `AssetBundle` behind inner-layer ports |
| Structural | **Facade** | [GameServiceFacade](app/lib/presentation/game/game_service_facade.dart) | Simplifies start, move, undo, redo, finish/outbox trigger and event-driven audio behind one presentation entry point for `GameViewModel` |
| Behavioral | **Strategy** *(mandatory)* | [IGameRules](packages/hexa_engine/lib/src/core/game_rules.dart), [IScoringPolicy](packages/hexa_engine/lib/src/scoring/scoring_policy.dart), [IPieceSource](packages/hexa_engine/lib/src/pieces/piece_source.dart), [IProgressModel](packages/hexa_engine/lib/src/progress/progress_model.dart), [ITransferDirectionPolicy](packages/hexa_engine/lib/src/variants/sort/cascade_transfer_resolver.dart), [CellRenderer](app/lib/presentation/game/hex_board_view.dart), [IMoveInput](app/lib/presentation/game/game_ui_module.dart) | Swaps turn rules, scoring formulas, piece generators, progress models, Sort tie-breaking, cell painting and gesture mapping without branching on `gameId` |
| Behavioral | **Template Method** | [AbstractGameRules.playTurn](packages/hexa_engine/lib/src/core/game_rules.dart) | Fixes the invariant turn skeleton (`isValid` → `apply` → `resolve` → `afterResolve`) while variants override only the individual steps |
| Behavioral | **Observer** | [GameEngine.events](packages/hexa_engine/lib/src/core/game_engine.dart) (`Stream<GameEvent>`), `ChangeNotifier` ViewModels | Exposes typed events through a broadcast stream and lets widgets observe view-model changes. The gameplay facade forwards returned turn events to [AudioManager](packages/hexa_infrastructure/lib/src/audio/audio_manager.dart) |
| Behavioral | **Command & Memento** | [MoveCommand](packages/hexa_engine/lib/src/core/move_history.dart), [GameMemento](packages/hexa_engine/lib/src/core/move_history.dart), [MoveHistory](packages/hexa_engine/lib/src/core/move_history.dart) in [UndoableGameEngine](packages/hexa_engine/lib/src/core/undoable_game_engine.dart) | Encapsulates each accepted move alongside opaque `before`/`after` snapshots (board, score, turn and RNG cursor) for deterministic 1-move undo in Merge |
| Behavioral | **State** | [SessionState](packages/hexa_application/lib/src/session/game_session.dart) (`MenuState`, `PlayingState`, `ResolvingState`, `PausedState`, `GameOverState`, `VictoryState`) | Governs legal transitions in `GameSession`, including Merge's post-2048 `VictoryState.onContinue()` transition back into endless play |
| Behavioral | **Iterator** | [HexGeometry.line / ring](packages/hexa_engine/lib/src/geometry/hex_geometry.dart), [HexBoard.line / ring / neighborsOf](packages/hexa_engine/lib/src/board/hex_board.dart) | Lazily traverses axial lines, concentric rings and 6-direction neighborhoods via `sync*` generators without exposing `_cells` storage |

#### Pattern excerpts

<details>
<summary>Abstract Factory</summary>

```dart
BoardShape createBoardShape(GameSetup setup);

IPieceSource<TPiece> createPieceSource(GameSetup setup);

IGameRules<TCell, TMove, TState> createRules(GameSetup setup);

IScoringPolicy<TState> createScoring(GameSetup setup);

IProgressModel createProgressModel();
```

[Source](packages/hexa_engine/lib/src/core/variant_factory.dart)

</details>

<details>
<summary>Builder</summary>

```dart
final setup = SortLevelBuilder()
    .withLevelId(LevelId(levelId))
    .withBoardRadius(radius)
    .withGoal(goal)
    .withColors(colors)
    .withSeed(seed)
    .build();
```

[Source](packages/hexa_infrastructure/lib/src/levels/sort_level_parser.dart)

</details>

<details>
<summary>Prototype</summary>

```dart
IRandom copy() => SeededRandom(seed, cursor: _cursor);
```

[Source](packages/hexa_engine/lib/src/core/random.dart)

</details>

<details>
<summary>Single-instance DI</summary>

```dart
final sharedAudio =
    audio ??
    AudioManager(
      player: FlutterSoundPlayer(),
      defaultSound: AudioManager.defaultEventSound,
    );
final settings = SettingsController(
```

[Source](app/lib/composition/suite_composition.dart)

</details>

<details>
<summary>Decorator</summary>

```dart
final class LoggingUseCase<I, O> implements UseCase<I, O> {
  const LoggingUseCase(this.name, this.inner, this.logger);

  final String name;
  final UseCase<I, O> inner;
  final ILogger logger;
```

[Source](packages/hexa_application/lib/src/aspects/logging_use_case.dart)

</details>

<details>
<summary>Adapter</summary>

```dart
final class DioApiGateway
    implements IAuthGateway, IProgressGateway, ILeaderboardGateway {
```

[Source](packages/hexa_infrastructure/lib/src/network/dio_api_gateway.dart)

</details>

<details>
<summary>Facade</summary>

```dart
Future<Result<MoveResult, AppFailure>> move(
  MoveRequest<TMove> request,
) async {
  final result = await _move.execute(request);
  if (result case Success(value: final moveResult)) {
    moveResult.events.forEach(_audio.onEvent);
  }
  return result;
}
```

[Source](app/lib/presentation/game/game_service_facade.dart)

</details>

<details>
<summary>Piece composition</summary>

```dart
Piece(Map<HexCoord, TCell> offsets)
  : _offsets = Map<HexCoord, TCell>.unmodifiable(offsets) {
  if (_offsets.isEmpty) {
    throw ArgumentError.value(offsets, 'offsets', 'must not be empty');
  }
}

final Map<HexCoord, TCell> _offsets;
```

[Source](packages/hexa_engine/lib/src/pieces/piece.dart)

</details>

<details>
<summary>Strategy</summary>

```dart
final result = _rules.playTurn(before, move);
```

[Source](packages/hexa_engine/lib/src/core/game_engine.dart)

</details>

<details>
<summary>Template Method</summary>

```dart
TurnResult<TState> playTurn(TState state, TMove move) {
  if (!isValid(state, move)) {
    return TurnResult<TState>(state, [
      MoveRejected(MoveRejected.invalidMoveReason),
    ]);
  }
  final events = <GameEvent>[];
  final applied = apply(state, move, events);
  final resolved = resolve(applied, events);
  return TurnResult<TState>(afterResolve(resolved, events), events);
}

/// Applies [move], which [isValid] accepted.
```

[Source](packages/hexa_engine/lib/src/core/game_rules.dart)

</details>

<details>
<summary>Observer</summary>

```dart
Stream<GameEvent> get events => _events.stream;
```

[Source](packages/hexa_engine/lib/src/core/game_engine.dart)

</details>

<details>
<summary>Command and Memento</summary>

```dart
class HistoryEntry<TMove, TState> {
  const HistoryEntry({
    required this.command,
    required this.before,
    required this.after,
  });

  final MoveCommand<TMove, TState> command;

  final GameMemento<TState> before;
```

[Source](packages/hexa_engine/lib/src/core/move_history.dart)

</details>

<details>
<summary>State</summary>

```dart
void onPause(GameSession<TCell, TMove, TState> ctx) =>
    ctx.transitionTo(PausedState<TCell, TMove, TState>());
```

[Source](packages/hexa_application/lib/src/session/game_session.dart)

</details>

<details>
<summary>Iterator</summary>

```dart
Iterable<HexCoord> line(HexAxis axis, int value) =>
    HexGeometry.line(shape, axis, value);
```

[Source](packages/hexa_engine/lib/src/board/hex_board.dart)

</details>

### SOLID principles

| Principle | Concrete code example | Executable verification |
| --- | --- | --- |
| **SRP** | [HexGeometry](packages/hexa_engine/lib/src/geometry/hex_geometry.dart) owns axial math; [LineClearResolver](packages/hexa_engine/lib/src/variants/lines/line_clear_resolver.dart), [CascadeTransferResolver](packages/hexa_engine/lib/src/variants/sort/cascade_transfer_resolver.dart) and [SlideMergeResolver](packages/hexa_engine/lib/src/core/mergeable.dart) own resolution; [HexBoardView](app/lib/presentation/game/hex_board_view.dart) owns rendering; [DriftProgressRepository](packages/hexa_infrastructure/lib/src/persistence/drift_progress_repository.dart) owns SQLite persistence | Each responsibility has isolated unit tests ([line_clear_resolver_test.dart](packages/hexa_engine/test/line_clear_resolver_test.dart), [slide_merge_resolver_test.dart](packages/hexa_engine/test/slide_merge_resolver_test.dart), [drift_progress_repository_test.dart](packages/hexa_infrastructure/test/persistence/drift_progress_repository_test.dart)) |
| **OCP** | [GameCatalog](packages/hexa_application/lib/src/session/game_catalog.dart), [GameScreen](app/lib/presentation/screens/game_screen.dart) and [Home](app/lib/presentation/screens/home.dart) discover variants from registered `GameModule` + `IGameUiModule` pairs without `switch (gameId)` game logic | [game_engine_test.dart](packages/hexa_engine/test/game_engine_test.dart) runs the engine with a fake test cell; [presentation_architecture_test.dart](app/test/presentation_architecture_test.dart) bans variant types from shared screens |
| **LSP** | `HexaLinesRules`, `HexaSortRules` and `HexaMergeRules` honour [IGameRules](packages/hexa_engine/lib/src/core/game_rules.dart): invalid moves emit `MoveRejected` and leave board, score, history and `IRandom.cursor` intact | `GameEngine.play` throws `StateError` if rules advance the previous state's generator ([undoable_game_engine_test.dart](packages/hexa_engine/test/undoable_game_engine_test.dart)) |
| **ISP** | [IUndoable](packages/hexa_engine/lib/src/core/undo_capabilities.dart) and [IRedoable](packages/hexa_engine/lib/src/core/undo_capabilities.dart) are segregated from `GameEngine`, and [Mergeable<T>](packages/hexa_engine/lib/src/core/mergeable.dart) is segregated from `HexBoard<TCell>` | Merge uses `UndoableGameEngine` while Lines and Sort run on `GameEngine` without stubbed undo methods |
| **DIP** | All 14 use cases in `hexa_application` depend exclusively on abstract ports (`IProgressRepository`, `IScoreQueue`, `ILevelSource`, `IAuthGateway`, `IProgressGateway`, `ILeaderboardGateway`, `ISessionStore`, `IClock`, `ISeedProvider`, `ILogger`) | [packages/hexa_application/test/architecture_test.dart](packages/hexa_application/test/architecture_test.dart) fails CI if Layer 2 imports anything outside `hexa_engine` |

### Aspect-oriented programming (NFR-006)

Every application operation implements [UseCase<I, O>](packages/hexa_application/lib/src/use_cases/use_case.dart) and is wrapped at the composition root ([AppProviders](app/lib/composition/app_providers.dart), [AuthComposition](app/lib/composition/auth_composition.dart), [LeaderboardComposition](app/lib/composition/leaderboard_composition.dart)) with [LoggingUseCase](packages/hexa_application/lib/src/aspects/logging_use_case.dart) — no external AOP library is used:

```dart
final tracedMove = LoggingUseCase('ApplyMoveUseCase', ApplyMoveUseCase(), logger);
final outcome = await tracedMove.execute(request);
```

`LoggingUseCase` intercepts all 14 business operations (`StartGame`, `ApplyMove`, `UndoMove`, `RedoMove`, `SaveProgress`, `LoadProgress`, `LoadLevels`, `Login`, `Register`, `HasSession`, `SignOut`, `SyncProgress`, `SyncLeaderboard`, `GetLeaderboard`) across every variant automatically. It records `started`, `succeeded` or `failed` and elapsed milliseconds through an injected [ILogger](packages/hexa_application/lib/src/ports/logger.dart) port, forwards `Failure<O, AppFailure>` outcomes unchanged, logs unexpected exception types before rethrowing with the original stack trace, and keeps credentials, tokens and payloads out of the log ([logging_use_case_test.dart](packages/hexa_application/test/logging_use_case_test.dart)).

## Running tests

From the workspace root, check formatting and static analysis:

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
```

Then run `dart test` in every package under `packages/` (`hexa_engine`, `hexa_application`, `hexa_infrastructure`) and `flutter test` in `app/`.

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

Tests follow AAA, `should_<result>_when_<condition>` naming, Testing APIs under `test/testing_api/` and Object Mothers under `test/mothers/` ([testing rules](harness/rules/testing.md)). [CI](.github/workflows/ci.yml) executes format, analyzer and all package + widget suites on every pull request, and the [release workflow](.github/workflows/release.yml) builds and attaches `app-release.apk` on `v*` version tags.

## AI usage

[AI_USAGE.md](AI_USAGE.md) lists the tools, tasks, prompts, review and changes made by the team. The individual records and test evidence are in [docs/ai-log](docs/ai-log). For example, [AI-021](docs/ai-log/AI-021.md) documents a missing turn counter in an earlier undo implementation and the tests used to verify restoration.

## Contributing

Use English Conventional Commits, branch from `develop` and send a pull request to `develop` for CI and peer review. See the [contributing guide](CONTRIBUTING.md).

## License

Released under the [MIT License](LICENSE).
