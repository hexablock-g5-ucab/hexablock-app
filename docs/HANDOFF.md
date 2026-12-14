# Handoff

## Current design reference

Use the [interactive model and PDF](diagrams/README.md) for UC-001. The merged logging decorator supports typed Result outcomes and preserves unexpected exceptions.


## Role C · 2026-11-24

The first v6.3 application contracts are exported by `package:hexa_application/hexa_application.dart`.
UseCase and LoggingUseCase are ready for composition with a concrete operation and ILogger adapter.
Next dependency for shared screens: agree on gesture and coordinate types with the board owner.

Snapshot of the real state of the repository so any teammate or agent can resume work.
Updated in the PR that closes each phase (template: `harness/templates/handoff_update_template.md`).

## Current state (2026-11-11)

- Repository bootstrapped from the team scaffold. No product code yet.
- Next phase: see `harness/context/phase_registry.md`.

## Design baseline · 2026-11-20

See the [class model](diagrams/README.md), [assessment scope](specs/requirements.md) and [AI-003](ai-log/AI-003.md). Review this documentation alongside the bootstrap PR. The next behaviour change starts with team approval of UC-001 and fixed-seed Merge replay tests.

## Role C · typed outcomes · 2026-11-25

Implement new application operations with `Future<Result<O, AppFailure>>`. Return a `Failure` for
an expected application rejection; let unexpected exceptions propagate. The decorator handles
both outcomes. Concrete gameplay and optional lookups are separate increments.

## Role B · l10n base · 2026-11-28

English (`en`) and Spanish (`es`) localization is configured via `app/l10n.yaml` and `app/lib/l10n/`.
Import `package:hexablock/l10n/l10n.dart` and wire `appLocalizationsDelegates` and `appSupportedLocales`
into `MaterialApp` (do not use `AppLocalizations.localizationsDelegates` directly because `material_ui`
uses its own `MaterialLocalizations`). Access strings via `context.l10n`. Add new keys to both
`app_en.arb` and `app_es.arb` in strict alphabetical order using prefixes `auth_`, `common_`,
`lines_`, `merge_`, or `sort_`, then re-run `cd app && flutter gen-l10n`.

## Role B · rules specification · 2026-11-28

Canonical game rules and boundary cases for Sort (no stars), Lines (with base/combo scoring pending `UC-002`), and Merge (including v6.3 `GoalReached` + `ongoing` and 1-move undo limits) live in [docs/RULES.md](RULES.md). Use Section 5's edge-case matrix when deriving unit tests for `hexa_engine/lib/src/variants/`.
## Role B · Sort level schema & catalog · 2026-11-28

`schemas/level.schema.json` matches `hexablock-api`'s v6.3 `SortLevelSpecValidator` (`score` and
`colors` goals; no `hexa-fit`, `stars`, or `"goals"`). Ten bundled Sort levels live in
`assets/levels/sort/sort-001.json`..`sort-010.json` and are checked in CI by
`packages/hexa_infrastructure/test/levels/sort_levels_schema_test.dart`. Next for Sort after
`feat/core` lands: `hexa_engine/variants/sort`, `SortLevelBuilder`, and `SortLevelParser`.

## Role B · core slide-merge, TileColor & ILevelBuilder · 2026-12-02

`package:hexa_engine/hexa_engine.dart` now exports `Mergeable<T>`, `SlideResult<T>`,
`SlideMergeResolver<T>` (summing all turn merges and returning `0` when `valueOf` is omitted),
shared `TileColor` (`src/pieces/tile_color.dart` for both Lines and Sort), and
`ILevelBuilder<TSetup>`. `LevelProgress` follows in a stacked PR once PR #30 (`IProgressModel`,
`GameResult`, `LevelId`) lands on `develop`.

UC-002 Lines uses the shared Piece, TileColor and GameEngine. Its state owns the tray and a turn-local random snapshot.

The playable Lines route uses distinct-cell scoring from UC-002 and supports English and Spanish throughout the match.

## Role D · network gateway · 2026-12-02

UC-003 (FR-015, FR-016) ports and value types are exported by `package:hexa_application/hexa_application.dart`: `IAuthGateway`, `ISessionStore`, `IProgressGateway`, `Session`, `Progress`, `LoginRequest`, `RegisterRequest`, `EmailAddress` and `Unit`. `DioApiGateway`, `ProblemJsonMapper`, `LocalSessionStore` and `ISecretStorage` are exported by `package:hexa_infrastructure/hexa_infrastructure.dart` (dio 5.11.1, [ADR-0004](adr/0004-dio-http-client.md)). The gateway maps every error to an `AppFailure` kind (BR-003-5) and sends the stored token only on progress calls. Next: `LoginUseCase`, `RegisterUseCase` and `SyncProgressUseCase` (Sebastián); in `app/`, an `ISecretStorage` on `flutter_secure_storage` (needs approval) and a `Dio` with timeouts and the API base URL in `AppProviders`. Open questions are listed in [UC-003](specs/use-cases/UC-003-sign-in-and-progress-sync.md).

## Role D · network wiring · 2026-12-02

`app/` can now build the network side of UC-003. `NetworkComposition` (`app/lib/composition/network_composition.dart`) creates one `Dio` (connect 10 s, send 10 s, receive 15 s), the `DioApiGateway` and the `LocalSessionStore` on `KeystoreSecretStorage` (`flutter_secure_storage` 11.2.0, [ADR-0005](adr/0005-flutter-secure-storage.md)). The API address comes from `--dart-define=API_BASE_URL` and defaults to the deployed Railway API; see [app/README.md](../app/README.md#api-address). The main Android manifest now declares INTERNET, so the release APK can reach the API. Next (Sebastián): create `NetworkComposition` once in `AppProviders` and pass `sessionStore`, `auth` and `progress` to `LoginUseCase`, `RegisterUseCase` and `SyncProgressUseCase`; login tests can inject `storage:` and `transport:`. Pending: a device observation of sign-in and sync once the login screen exists.

## Role C · variant factory, session use cases & layered Lines UI · 2026-12-02

`package:hexa_engine/hexa_engine.dart` exports `GameSetup`, `GameVariantFactory`, `PolyhexCatalog`, `LinesComboScoring`, `LinesStreakBonus` and `HexaLinesFactory`. `package:hexa_application/hexa_application.dart` exports `GameSession` with `SessionState` (`MenuState`, `PlayingState`, `ResolvingState`, `PausedState`, `GameOverState`, `VictoryState`), `GameCatalog`, `GameModule`, `ISeedProvider`, `IClock`, `StartGameUseCase`, `ApplyMoveUseCase`, `UndoMoveUseCase` and `RedoMoveUseCase`. `app/` routes `GameScreen` → `GameViewModel` → `GameServiceFacade` → `LoggingUseCase`-decorated use cases via `AppProviders` and `HexaLinesModule` (Sort and Merge register their `GameModule` + `IGameUiModule` in `AppProviders`).

To complete FR-004 and FR-012, wire `SaveProgressUseCase` with `HighScoreProgress` once `DriftProgressRepository` (`IProgressRepository`) lands on `develop`.

## Role C · progress, level & leaderboard contracts + SaveProgress / LoadLevels · 2026-12-02

`package:hexa_application/hexa_application.dart` now exports `IProgressRepository`, `ILevelSource`, `IScoreQueue` (`QueueId`, `ScoreEntry`, `QueuedScore`), `ILeaderboardGateway` (`LeaderboardQuery`, `LeaderboardEntry`, `Leaderboard`), `SaveProgressUseCase` and `LoadLevelsUseCase` ([UC-004](specs/use-cases/UC-004-progress-and-levels.md)). `DriftProgressRepository`, `DriftScoreQueue`, `DioApiGateway` leaderboard methods, and `AssetLevelSource` / `RemoteLevelSource` / `FallbackLevelSource` can now implement these exact v6.3 contracts.

## Role C · account, progress sync & leaderboard use cases · 2026-12-03

`package:hexa_application/hexa_application.dart` now exports `LoginUseCase`, `RegisterUseCase`, `SyncProgressUseCase`, `SyncLeaderboardUseCase` and `GetLeaderboardUseCase` ([UC-005](specs/use-cases/UC-005-account-sync-and-leaderboard.md)). The v6.3 application layer has 11 business use cases, the `UseCase` interface and the `LoggingUseCase` decorator. Auth, leaderboard and the UI sync triggers still need wiring in `AppProviders`. Share one progress repository between match saves and sync for each app instance. Use one score queue for leaderboard sync. Ambiguous remote acknowledgements still need API idempotency before enabling automatic retries.

## Role B · core LevelProgress · 2026-12-02

`package:hexa_engine/hexa_engine.dart` now exports `LevelProgress` (`src/progress/level_progress.dart`), completing Role B's core block for `hexa_engine`. It implements `IProgressModel` with value-typed `LevelId`, zero-padded `isUnlocked` + optional `levelOrder`, unmodifiable `completed` / `toJson()` outputs, and atomic `FormatException` validation on `restore()`. Following v6.3 and `RULES.md` (no wall-clock `DateTime` inside `hexa_engine`), `toJson()` emits `{'completed': List<String>}` (forwarded inside `data` by `ProgressWire`). Next for Role B: Hexa Sort rules/goals/builder/UI (`hexa_engine/variants/sort/`, `AssetLevelSource`, `HexaSortModule`) and Hexa Merge (`hexa_engine/variants/merge/`, `HexaMergeModule`).

## Role D · local persistence · 2026-12-03

`package:hexa_infrastructure/hexa_infrastructure.dart` now exports `AppDatabase`, `DriftProgressRepository` (`IProgressRepository`, FR-012) and `DriftScoreQueue` (`IScoreQueue`, FR-017), on drift and SQLite ([ADR-0006](adr/0006-drift-local-database.md)). `app/` has `PersistenceComposition` (`lib/composition/persistence_composition.dart`), which builds one database file, `hexablock.sqlite`, in the documents directory, with `progress` and `scores` on it. Nothing stored loads as an empty `Progress`; corrupt stored progress returns `invalidInput` and is not overwritten; storage exceptions return `unavailable`. Next (Sebastián): in `AppProviders`, create `PersistenceComposition()` once and pass the same `progress` to `SaveProgressUseCase` and `SyncProgressUseCase`, and `scores` to `SaveProgressUseCase` and `SyncLeaderboardUseCase`; a second instance would bypass `serializeGameOperation` and could leave the lower record. Then pass `SaveProgressUseCase` as `finishUseCase` to `GameServiceFacade` and call `finish` at game over. Known limit with the current ports: if `IScoreQueue.enqueue` fails after the record was saved, that leaderboard entry is lost; the fix is an `IUnitOfWork` port (follow-up for Sebastián). The class model lists a `level_progress` table that was not created, because level progress is JSON in `game_progress`; the diagram owner should confirm or update the note. Pending: the two-phase phone test, from `app/` with airplane mode on: `flutter test integration_test/persistence_restart_test.dart -d <device-id> --dart-define=PERSISTENCE_PHASE=write`, then `adb shell am force-stop com.ucab.hexablock`, then the same `flutter test` command with `--dart-define=PERSISTENCE_PHASE=read`. Daniel will post the result in the PR.

## Role D · leaderboard and levels gateway · 2026-12-03

`DioApiGateway` now also implements `ILeaderboardGateway` (FR-017): `submit` posts to `/games/{gameId}/scores` with the token and succeeds only when the answer is the stored score of that game, and `top` reads the public leaderboard with `limit=50`. `NetworkComposition` exposes it as `leaderboard`. `RemoteLevelSource` (`ILevelSource`, FR-018, exported from `hexa_infrastructure`) reads the public `/games/{gameId}/levels`, checks the identity fields of each envelope and hands it to the `levelParser` of the game in `GameCatalog`; one level that fails fails the whole list with `unavailable`. It is not wired yet: next (Role B), the Sort module must offer a `levelParser`, and then `AssetLevelSource` and `FallbackLevelSource` can wrap the remote source. `ProgressWire` now sends the `completed` list of a level game as the API `levels` field, dated with the sync time in UTC, and maps it back as `completed`, present even when empty, so completions from another device are kept and a fresh install no longer fails the first Sort save after a sync (UC-003 BR-003-10 to BR-003-12). Next (Sebastián): in `AppProviders`, pass `NetworkComposition.leaderboard` to `SyncLeaderboardUseCase` and `GetLeaderboardUseCase`. Blocking for the score queue: a score the server rejects with `400` stops `SyncLeaderboardUseCase` at that entry forever, so the use case needs a rule for rejected entries.

## Role D · auth screens · 2026-12-03

`app/` now has the UC-003 sign-in and registration screens (FR-015): `SignInScreen` and `RegisterScreen` (`lib/presentation/screens/`), driven by `SignInViewModel` and `RegisterViewModel` (`lib/presentation/auth/`), which use only `LoginUseCase`, `RegisterUseCase` and `SyncProgressUseCase`. `AuthComposition` (`lib/composition/auth_composition.dart`) builds them; `AppProviders`, `home.dart` and `main.dart` are unchanged. Input is checked against the API rules before sending; field errors show under their field and server failures in one banner. After a sign-in, the progress of every game passed in `games` is synced, and a sync failure does not undo the sign-in. Registering does not sign in: `RegisterScreen` pops back to sign-in, which fills in the email and shows the account-created notice. Next (Sebastián): create `AuthComposition.from(network, persistence, games: catalog.all().map((m) => m.id).toList(), logger: ...)` once, with the same `NetworkComposition` and `PersistenceComposition` instances `AppProviders` uses, since a second progress store would bypass `serializeGameOperation`; push `SignInScreen(createViewModel: auth.createSignInViewModel, createRegisterViewModel: auth.createRegisterViewModel, onSignedIn: ...)` from Home, with `notice: AuthNotice.sessionExpired` when the API answers `401`. Follow-ups: a sign-out use case in `hexa_application` (A11, not in this PR), a shared palette (the auth screens hold a private copy), an info icon for the session-expired notice (it uses the account-created check icon), and an in-app language selector, with the owner to be agreed in the group; the English texts were not checked on a device.

## Role C · Lines finish wiring & local best-score selector · 2026-12-03

AI usage: [AI-035](ai-log/AI-035.md).

`GameViewModel` now records accepted moves and `IClock` elapsed duration and dispatches `GameResult` once per terminal match through `GameServiceFacade.finish` → `LoggingUseCase('SaveProgressUseCase', SaveProgressUseCase(...))` wired in `AppProviders`. Failed queue submissions can be retried idempotently via `retrySaveIfNeeded()` without duplicating saved progress, and `startNewGame()` resets terminal tracking for `Retry`. `Home` reads `AppProviders.loadBestScore(HexaLinesFactory.gameId)` and displays localized `common_bestScore` (`lines-best-score`), refreshing on return from gameplay. `AppProviders` accepts `progressRepository:` and `scoreQueue:` (defaulting to `InMemoryProgressRepository` and `InMemoryScoreQueue` until Daniel's `DriftProgressRepository` and `DriftScoreQueue` land).

## Role C · suite catalog selector, shared outcomes & full `AppProviders` composition · 2026-12-03

AI usage: [AI-036](ai-log/AI-036.md).

`AppProviders` now wires the gameplay, levels and leaderboard `UseCase`s through `LoggingUseCase` (`StartGame`, `ApplyMove`, `UndoMove`, `RedoMove`, `SaveProgress`, `LoadLevels`, `SyncLeaderboard`, `GetLeaderboard`), shares one `AudioManager` instance (`setMuted` / `isMuted` + per-module `registerSounds`), preserves reified `TMove` via `VariantRegistration<TMove>` / `TypedGameUiScreenMixin<TMove>`, and exposes route slots (`levelSelectScreenBuilder`, `settingsScreenBuilder`, `authScreenBuilder`, `leaderboardScreenBuilder`) for Role B and Role D screens. `Home` renders registered variants straight from `GameCatalog` with localized `common_bestScore` / `common_levelsProgress` summaries, and swipe-enabled boards claim pan gestures past `kTouchSlop` to handle vertical and diagonal Merge gestures inside the scroll view. Sort requires a registered level selector before its card can be opened. Advancing from a terminal victory waits for the save result.

## Role C / D · Drift composition for Lines

The app entry point supplies both local ports from one Drift database ([PR #41](https://github.com/hexablock-g5-ucab/hexablock-app/pull/41)). Completed levels live in the game progress JSON. Record and queue writes remain separate; transactional rollback when enqueue fails is a follow-up. Pending device check: finish Lines in airplane mode, force-stop, reopen, confirm the Home record, and inspect the corresponding queued score.

Auth routes will use AuthComposition after #45, sharing the startup NetworkComposition and persistence.

## Role B · Hexa Merge rules · 2026-12-03

`package:hexa_engine/hexa_engine.dart` now exports the Hexa Merge domain module (`src/variants/merge/`): `MergeTile`, `Slide`, `IMergeTileSource`, `TileSpawner` (`pFour` 0.10 → 0.40), `MergeState`, `TilesMerged`, `TargetReached`, `MergeSumScoring` and `HexaMergeRules` with full `UndoableGameEngine` RNG-replay compatibility (`BR-001-2`). Next for Merge (building on `GameVariantFactory`, `GameSetup`, `GameSession` from #36): `HexaMergeFactory` and `HexaMergeModule` (enforcing the 3-undo / 5-move UI rule) wired into `AppProviders` and `Home`.
## Role B · Hexa Sort rules · 2026-12-03

`package:hexa_engine/hexa_engine.dart` now exports the pure Hexa Sort domain module (`src/variants/sort/`): `ColorStack`, `PlaceStack`, `Transfer`, `ITransferDirectionPolicy`, `ExistingToPlacedPolicy`, `CascadeResult`, `CascadeTransferResolver`, `ILevelGoal`, `ScoreGoal`, `ColorsClearedGoal`, `TimeTiers`, `SortGoalScoring`, `StackTransferred`, `StackCompleted`, `SortState`, `SortStackSource`, `HexaSortRules`, `SortLevelBuilder`, and `HexaSortFactory` (`GameId('hexa-sort')`). Next for Role B: `SortLevelParser`, `AssetLevelSource`, and `FallbackLevelSource` under `packages/hexa_infrastructure/lib/src/levels/` (connecting into `RemoteLevelSource` and `GameCatalog`), followed by `HexaSortModule` + level selector UI.

## Role B · Sort level parser & loaders · 2026-12-03

`package:hexa_infrastructure/hexa_infrastructure.dart` now exports `SortLevelParser` (`ILevelParser`, compatible with both local JSONs and `RemoteLevelSource` from `#42`), `ILevelAssetLoader`, `AssetLevelSource` (sorted `(order, levelId)`), and `FallbackLevelSource` (keeping `unsupported` intact without falling back). Next for Role B: register `HexaSortModule` (`levelParser: Some(const SortLevelParser())`) + `FlutterAssetLevelLoader` + `HexaMergeModule` in `AppProviders`.

## Role B · Hexa Sort playable UI · 2026-12-04

`app/lib/features/sort/` delivers `SortPalette`, `SortCellRenderer`, `SortMoveInput` (tap-to-place + injected `IClock Function()`), and `HexaSortModule` (`GameModule` + `IGameUiModule<PlaceStack>`) with 13 alphabetical `sort_*` l10n keys. Following Clean Architecture review feedback, `SortMoveInput` and `HexaSortModule` take `clockFactory` and optional `levelParser` from the composition root without importing `hexa_infrastructure`, enforced across `lib/features/` by `app/test/presentation_architecture_test.dart`. Next for Role B: `FlutterLevelAssetLoader`, `SortLevelsViewModel`, `SortLevelsScreen`, and composition wiring.
## Role D · leaderboard screen · 2026-12-04

`app/` now has the UC-005 leaderboard screen (FR-017): `LeaderboardScreen` (`lib/presentation/screens/`), driven by `LeaderboardViewModel` (`lib/presentation/leaderboard/`), which uses only `GetLeaderboardUseCase` and never sends pending scores. `LeaderboardComposition` (`lib/composition/leaderboard_composition.dart`) takes an `ILeaderboardGateway`, the games in tab order and an `ILogger`, and builds its own decorated use case; `AppProviders`, `home.dart` and `main.dart` are unchanged. A game played in levels (`LeaderboardGame.levels`) shows level chips and is the only one that sends `levelId`; its level ids come from the caller. Rows keep the server's order with rank = position + 1, at most 50. The title reuses PR #44's `common_leaderboardTitle` key and texts, so both PRs add the same ARB line. Next (Sebastián, after PR #42 merges): pass `LeaderboardComposition(gateway: network.leaderboard, games: [...]).buildScreen` as `leaderboardScreenBuilder`, with the same `NetworkComposition` instance `AppProviders` uses and the Sort level ids from `LoadLevelsUseCase` / `RemoteLevelSource` (snippet in `app/README.md`). Follow-ups: highlighting the signed-in player's row (needs a player id in `Session` and in the rows), a shared palette (a fourth private copy), and an in-app language selector; the English texts and real API data were not checked on a device.

## Role B · Sort level selection & bundled assets · 2026-12-04

`app/assets/levels/sort/sort-001.json`..`sort-010.json` are declared in `app/pubspec.yaml` (verified byte-identical to `assets/levels/sort/`). `FlutterLevelAssetLoader` lives under `app/lib/platform/flutter_level_asset_loader.dart` (`ILevelAssetLoader`), keeping `app/lib/features/levels/` (`SortLevelsViewModel`, `SortLevelsScreen`) free of `hexa_infrastructure` imports (`presentation_architecture_test.dart`). Next for Role B: wire `FallbackLevelSource(primary: RemoteLevelSource, fallback: AssetLevelSource)`, `HexaSortModule`, and `SortLevelsScreen` into `AppProviders` (`levelSelectScreenBuilder`) once `#44` merges, followed by Hexa Merge UI and Settings.

## Role B · Settings screen (audio mute & live ES/EN language) · 2026-12-05

`app/lib/features/settings/` delivers `SettingsController` and `SettingsScreen` (`FR-013`, `FR-014`) plus 6 alphabetical `common_*` l10n keys (`common_languageEnglish`, `common_languageSpanish`, `common_languageSystem`, `common_soundLabel`, `common_soundMuted`, `common_soundOn`). `SettingsController` accepts an optional `onMutedChanged` callback so composition wiring can connect `AppProviders.setMuted` and bind `MaterialApp.locale` once `#44` lands on `develop`, with zero `hexa_infrastructure` dependencies.

## Role B · Hexa Merge playable UI · 2026-12-05

`package:hexa_engine/hexa_engine.dart` exports `HexaMergeFactory`, `docs/RULES.md` §4 reflects 1-move undo via `UndoableGameEngine(historyCapacity: 1)` whenever history exists (team Option B, preserving `BR-001-2` RNG replay), and `app/lib/features/merge/` delivers `MergePalette`, `MergeCellRenderer`, `MergeMoveInput` (6-direction swipe input), and `HexaMergeModule` (with a 6-direction action pad below the board, `target` / `bestTile` / `merge-target-reached` header indicator, and 13 alphabetical `merge_*` localizations across `en`/`es`). Next for Role B: wire `HexaMergeModule`, `HexaSortModule`, `SortLevelsScreen`, and `SettingsScreen` into `AppProviders`/`Home`.

## Role B · Real audio manager & platform adapter · 2026-12-06

`package:hexa_infrastructure/hexa_infrastructure.dart` now exports pure-Dart `ISoundPlayer`, `NoOpSoundPlayer`, and `AudioManager` (`defaultEventSound`, `defaultMusicAsset`, `startMusic()`, `stopMusic()`, `setMuted` stop/resume lifecycle, exception-safe async playback), while `app/lib/presentation/game/game_service_facade.dart` re-exports them cleanly for backward compatibility. `app/lib/platform/flutter_sound_player.dart` wraps `audioplayers: ^6.8.1` ([ADR-0007](adr/0007-audioplayers-sound-adapter.md)) behind `IAudioDeck`, and 11 synthesized PCM `.wav` assets live under `app/assets/audio/` (`verified via rootBundle`). Next for composition in `main.dart`: inject `AudioManager(player: FlutterSoundPlayer(), defaultSound: AudioManager.defaultEventSound)` into `AppProviders` and call `startMusic()` / connect `SettingsController(onMutedChanged: providers.setMuted)`.

## Role C · Suite integration

The entry point registers Sort and Merge and connects Settings and Ranking.
Sort uses the API with bundled levels as fallback, and the picker shares the
match progress repository. Ranking gets Sort level IDs from the same level
loader. The suite starts platform music through FlutterSoundPlayer (#54) and shares mute with Settings.
Pending-score submission and release-device validation are follow-ups. See [AI-045](ai-log/AI-045.md).

## Role B · Audio focus, SFX pool, music race & Sort topRun badge · 2026-12-07

`AudioManager` now serializes `startMusic()`, `stopMusic()`, and `setMuted()` transitions via `_scheduleMusicStep`/`_musicRevision` (stopping music strictly after in-flight startup finishes when muted mid-flight, discarding stale queued starts, and awaiting pending steps in `dispose()`), and skips unmapped `ScoreChanged` events so `default_event.wav` no longer overlaps clear/victory sounds. `FlutterSoundPlayer` configures explicit `AudioContext` (`AndroidAudioFocus.none` for SFX, `AndroidAudioFocus.gain` for BGM, `mixWithOthers` on iOS) with a bounded 4-deck `PlayerMode.mediaPlayer` SFX pool (`ADR-0007` updated). In Hexa Sort, `SortCellRenderer.badgeCountFor` renders `cell.topRun` instead of `cell.length`, and `HexaSortModule.sounds` maps `GoalReached` alongside `GameEnded`. Next: rebase/verify on real Android hardware together with `#55`/`#56` integration and follow up with board swipe gesture improvements in `HexBoardView`.

## Role B (Role C review) · Board swipe displacement & Scrollable priority · 2026-12-08

`HexBoardView` (`app/lib/presentation/game/hex_board_view.dart`) now resolves board swipes via net drag displacement (`directionForDisplacement` >= 24 px) with `directionFor` velocity fallback, wraps swipeable boards in `HitTestBehavior.opaque`, and claims drags at `max(4.0, baseSlop * 0.5)` inside `_EagerSwipePanRecognizer` so normal-speed and diagonal swipes in Hexa Merge reliably beat ancestor `ListView` scrolling while keeping tile taps intact. Pending: Role C review and Android device verification alongside the merged suite integration PRs.

## Role D · account session: sign out (UC-003 A11) · 2026-12-08

### What changed
- Home's profile button now opens `AccountScreen`. With a stored session it shows the account view ("Signed in", "Sign out"); without one it shows `SignInScreen` as before. Sign out clears the session and returns to Home. If clearing fails (A10), the player stays signed in and sees an error. No player name is shown, because `Session` holds only the token.
- `hexa_application` has two new use cases, `HasSessionUseCase` and `SignOutUseCase`, which `AuthComposition` decorates with `LoggingUseCase`. No port changed.
- Fix: after an account is created, the sign-in form now clears earlier field and form errors (`SignInViewModel.clearErrors`), so only the account-created notice shows.
- 3 new `auth_` strings in EN and ES.

### Files touched
- `packages/hexa_application/lib/src/use_cases/account_sync_and_leaderboard_use_cases.dart`
- `app/lib/composition/auth_composition.dart`, `app/lib/composition/suite_composition.dart`
- `app/lib/presentation/auth/account_view_model.dart` (new), `auth_ui_models.dart`, `sign_in_view_model.dart`
- `app/lib/presentation/screens/account_screen.dart` (new, part of `sign_in_screen.dart`), `sign_in_screen.dart`
- `app/lib/l10n/app_en.arb`, `app_es.arb` and the generated `app_localizations*.dart`
- Tests: `hexa_application` use-case suite and Testing API; `app` `auth_screens_test.dart`, `composition/auth_composition_test.dart`, new `composition/account_session_test.dart`, their Testing APIs and Mothers, and `presentation_architecture_test.dart`

### Verification
- `dart format --output=none --set-exit-if-changed .` with 0 changed; `flutter analyze` with no issues.
- Tests: `hexa_application` 65, `hexa_engine` 315, `hexa_infrastructure` 210 and `app` 252 passed. The mutation check is in [AI-050](ai-log/AI-050.md).
- Manual check: done by Daniel on an Android phone (release APK); the three flows passed.

### New tests
- `should_report_signed_in_when_a_session_is_stored`, `should_report_signed_out_when_no_session_is_stored`, `should_report_unavailable_when_the_session_cannot_be_read`, `should_clear_the_stored_session_when_the_player_signs_out`, `should_sign_out_when_no_session_is_stored`, `should_report_unavailable_and_keep_the_session_when_clearing_fails`
- `should_open_the_account_view_when_the_player_is_signed_in`, `should_open_the_sign_in_form_when_the_player_is_signed_out`, `should_clear_the_session_and_return_home_when_the_player_signs_out`, `should_open_the_sign_in_form_when_the_profile_is_reopened_after_signing_out`
- `should_log_the_sign_out_and_store_no_session_when_the_player_signs_out`
- `should_clear_the_stale_form_error_when_the_account_is_created`, `should_clear_the_stale_field_errors_when_the_account_is_created`, `should_show_the_account_view_when_a_session_is_stored`, `should_open_the_sign_in_form_when_the_session_cannot_be_read`, `should_keep_the_account_view_and_show_an_error_when_signing_out_fails`, `should_tell_the_caller_without_showing_the_form_when_the_player_signs_out`, `should_sign_out_once_when_the_player_taps_twice`

### Limitations
- Home's profile tooltip still says "Sign in" when the player is signed in. Changing it means editing `home.dart`.
- The player's name is not shown, because neither `Session` nor the JWT carries it.
- The English texts were not checked.

### Next recommended phase
Decide with the team whether the profile tooltip should follow the session.

## Role B (Role C review) · Tray drag-and-drop for Lines & Sort · 2026-12-08

`HexBoardView` exposes optional `enableTrayDrops = false` wrapping clipped hex cells in `DragTarget<int>` (`BoardGesture(kind: GestureKind.drag, trayIndex, to)`), while `HexaLinesModule` / `LinesMoveInput` and `HexaSortModule` / `SortMoveInput` wrap occupied tray slots in `Draggable<int>` with centered floating previews and keep `InkWell` tap-to-place intact (`GestureKind.tap` + `GestureKind.drag`). Merge (`enableSwipes: true`, `enableTrayDrops: false`) is unchanged. Next: review together with `#60` and `#57`, verify on release APK, then promote `develop` -> `main` and tag `v1.0.0`.

## Role D · sign out clears local data (UC-003 A11, BR-003-13) · 2026-12-08

### What changed
- Bug fixed: local progress and the score outbox belong to the device, not the player, so after A signed out, B's first sign-in uploaded A's progress into B's account (a new account showed "4 of 10 completed"), and A's pending scores would have been sent under B.
- `SignOutUseCase` now works in this order:
  1. With a stored session, it syncs each game's progress and pending scores (Lines, Sort, Merge).
  2. It then saves an empty `Progress(game, {})`, the fresh-install state, for every game and drops the pending scores.
  3. It clears the session last.
- Failures:
  - Only `unavailable` (offline, 5xx, 429, storage) stops it. The session, progress and queue are kept, and the account view shows the existing error banner.
  - An expired session (401/403) or a permanent refusal still clears everything.
  - A guest (no session) keeps their data.
- `AuthComposition` takes the score queue and the leaderboard gateway; sign out reuses the decorated `SyncProgressUseCase` and a decorated `SyncLeaderboardUseCase`. No port, presentation class or l10n string changed.
- `android:allowBackup="false"` in the release manifest, so a reinstall cannot restore an old database.
- Home and the Sort levels screen already reload from the store when they reappear, so they show the cleared progress without a restart (now tested).

### Files touched
- `packages/hexa_application/lib/src/use_cases/account_sync_and_leaderboard_use_cases.dart`
- `app/lib/composition/auth_composition.dart`, `app/lib/composition/suite_composition.dart`
- `app/android/app/src/main/AndroidManifest.xml`
- Tests:
  - `hexa_application`: the use-case suite, its Testing API and `account_sync_mother.dart`.
  - `app`: `composition/auth_composition_test.dart`, `composition/account_session_test.dart` and their Testing APIs.
  - `app`, new files: `mothers/account_data_mother.dart`, `platform/android_manifest_test.dart` and `testing_api/android_manifest_testing_api.dart`.
- Docs: UC-003 (A11, postcondition, BR-003-13, checks, decisions, differences 5 and 6), README status line, [AI-052](ai-log/AI-052.md), `AI_USAGE.md`, phase registry, improvement log.

### Verification
- `dart format --output=none --set-exit-if-changed .` with 0 changed; `flutter analyze` with no issues.
- Tests: `hexa_application` 74, `hexa_engine` 315, `hexa_infrastructure` 214 and `app` 280 passed, including the architecture tests. Mutation check: 12 of 12 killed ([AI-052](ai-log/AI-052.md)).
- Device check: done by Daniel on an Android phone (release APK from this branch):
  - A new account starts at 0 records and 0 of 10 Sort levels, and older accounts and completed levels come back from the server.
  - Sign out resets Home without a restart. Offline, it shows the banner and keeps the session and progress.
  - An offline Sort win reaches its leaderboard after resuming.
  - The session and progress survive a restart.
  - Lines was not played to game over.

### Limitations
- With an expired session, progress made since the last successful sync is lost from the device (approved).
- Android 12+ device-to-device transfer ignores `allowBackup`; excluding it needs `android:dataExtractionRules` (follow-up).
- Home and `SortLevelsViewModel` still read `IProgressRepository` directly (pre-existing).

## Role D · progress reads through LoadProgressUseCase (UC-004 Flow C) · 2026-12-09

### What changed
- New `LoadProgressUseCase` (`UseCase<GameId, IProgressModel>`) in `hexa_application`:
  - It looks up the game in `GameCatalog`, calls `createProgressModel()` and restores the stored `Progress` when it is not empty. It shares those steps with `SaveProgressUseCase`.
  - An unknown game or corrupt data gives `invalidInput`. A storage failure passes through.
- `AppProviders.loadProgressUseCase` is the `LoggingUseCase`-decorated instance. `loadBestScore` and `loadCompletedLevelCount` are gone.
- Home reads through it and still branches on each module's `progressKind`: `HighScoreProgress.best` for `highScore`, the number of `LevelProgress.completed` for `levels`. A `Failure` shows the defaults.
- `SortLevelsViewModel` takes the use case instead of `IProgressRepository`.
- `HighScoreProgress` gained a public `best` getter.
- Visible behaviour is unchanged: an empty store, a storage failure and corrupt data all show best score 0, 0 completed levels and only the first Sort level unlocked.
- `presentation_architecture_test.dart` scans every file under `app/lib/presentation` and `app/lib/features` for the store and gateway ports and for the `AppProviders` accessors that hand one out.
- UC-003 class-model difference 6 is resolved. No port, shared contract or dependency changed.

### Files touched
- `packages/hexa_engine/lib/src/progress/high_score_progress.dart`
- `packages/hexa_application/lib/src/use_cases/progress_and_levels_use_cases.dart`
- `app/lib/composition/app_providers.dart`, `app/lib/composition/suite_composition.dart`
- `app/lib/presentation/screens/home.dart`, `app/lib/features/levels/sort_levels_view_model.dart`
- Tests:
  - `hexa_engine`: the high-score progress test and its Testing API.
  - `hexa_application`: the progress and levels use-case test, its Testing API and Mother.
  - `app`: `presentation_architecture_test.dart`; `composition/progress_summary_test.dart`, rewritten to cover Home, with its Testing API and Mother; the Sort levels and game view model Testing APIs.
  - The `app` suite went from 280 to 275 tests:
    - 11 removed from `progress_summary_test.dart`, because they called the deleted `AppProviders` methods.
    - 6 added: 5 Home tests and 1 architecture test.
  - [AI-053](ai-log/AI-053.md) maps each removed test to what covers it now.
- Docs: UC-004 (Flow C, A8 to A11, acceptance checks), UC-003 difference 6, README use-case counts, [AI-053](ai-log/AI-053.md), `AI_USAGE.md`, phase registry, improvement log.

### Verification
- `dart format --output=none --set-exit-if-changed .` with 0 changed; `flutter analyze` with no issues.
- Tests: `hexa_application` 81, `hexa_engine` 316, `hexa_infrastructure` 214 and `app` 275 passed, including the architecture tests. The new architecture test was red first on `home.dart` and `sort_levels_view_model.dart`. Mutation check: 11 of 11 killed ([AI-053](ai-log/AI-053.md)).
- Device check: done by Daniel on an Android phone (release APK from this branch):
  - Home shows the stored Lines record and the Sort count, and the Sort levels screen shows completed, unlocked and locked levels.
  - A Sort win updates Home without a restart.
  - After sign out, Home shows 0 and Sort 0 of 10, with only level 1 unlocked.

### Follow-ups
- Class-diagram PR:
  - Add `LoadProgressUseCase` and its relations.
  - Add `HighScoreProgress` `+best: Score` and `AppProviders` `+loadProgressUseCase`.
  - Decide whether to draw Home and `SortLevelsViewModel`.
  - Also draw `GameViewModel ..> IClock` and `GameServiceFacade ..> AudioManager` (ADR-0007).
- Home has variant-specific branches; move title, icon and card to IGameUiModule in a separate PR.

## Role D · Home opens Lines directly (generic path) · 2026-12-10

### What changed
- Home no longer branches on `HexaLinesFactory.gameId` in `_openVariant`. Lines opens the game through `providers.buildGameScreen`, the same path as Merge. Sort keeps the level list through its `progressKind`.
- Removed the Lines-only guide screen `_Lines` (`app/lib/presentation/screens/lines.dart`) and its `part` line in `main.dart`.
- Removed the l10n keys used only by that screen (`lines_guideTitle`, `lines_guideGoal`, `lines_guideInstructions`, `lines_guideUnavailable`) from both ARB files and regenerated the localizations. `lines_play` (Sort levels screen) and `lines_title` stay.
- Removed `docs/screenshots/lines-guide.png` and its link in the README. [AI-047](ai-log/AI-047.md) still names the file in a list of renders; it is a historical record and is unchanged.
- `app/test/widget_test.dart`: the guide test became `should_open_the_lines_game_when_the_lines_card_is_tapped_<language>`; the back test and the three match tests start from the Lines card, with their assertions unchanged.
- No change to `hexa_engine`, `hexa_application`, `hexa_infrastructure`, `IGameUiModule`, `GameModule` or the class diagram (`_Lines` was never drawn).

### Verification
- See [AI-055](ai-log/AI-055.md) for the format, analyze and test results and the mutation check.
- Device check: done by Daniel on a Samsung SM G991B (Android 15, API 35) with `flutter run` on this branch. All five checks passed:
  - Tapping the Lines card on Home opens the game directly, with no guide.
  - One Back from the game returns to Home.
  - After a short Lines match played to defeat, Home shows the best score.
  - Sort still opens its level list and Merge still opens the game directly.
  - After switching the language in Settings, Lines still opens directly.

### Follow-ups
- Home's other variant-specific branches (card artwork, test keys, title and icon fallbacks) are unchanged and remain the follow-up listed in AI-053.

## Role B · Delivery documentation alignment · 2026-12-10

### What changed
- `docs/EXTENSIBILITY.md`: removed `"a state serializer"` from step 4 (`IStateSerializer` was retired in v6.3).
- `docs/RULES.md`: replaced `(exact scoring formula pending UC-002)` in the section 5 edge-cases table with the implemented `UC-002` formula.
- `docs/diagrams/class-diagram-app.html`: replaced the leftover `"Riverpod"` mention in the *Criterios de diseño* sidebar note with `SuiteComposition` / `AppProviders`.
- `README.md`: updated the AI log range from `AI-001.md`..`AI-047.md` to `AI-001.md`..`AI-056.md`.
- Recorded [AI-056](ai-log/AI-056.md) in `AI_USAGE.md` and `harness/context/phase_registry.md`.

### Verification
- Documentation-only diff (`git diff --stat`), local links verified, and zero remaining mentions of `state serializer`, `pending UC-002` or `Riverpod` in `docs/` and `README.md`.

## 1.0.2 visual release review

Build the PR head with `HEXABLOCK_PREVIEW=true` for a separate Android installation. The first candidate APK predates the compact controls and restored board width. Check both themes, rotate a Lines piece, confirm the Sort goal ring and level stars, and try a Merge swipe and undo. Open Settings through a signed-in account and verify language and mute changes. See [AI-059](ai-log/AI-059.md) for test scope and limitations.
