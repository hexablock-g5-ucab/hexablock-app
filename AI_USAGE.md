# AI Usage — client (hexablock-app)

Mandatory per section 7 of the project statement. Every significant use of AI gets one entry here
(summary row) and one detailed file in `docs/ai-log/AI-xxx.md`. Entries are closed when their PR is
merged: no field may stay "Pending" after merge.

The `harness/` workflow is adapted from the reference repositories of Group 8 (github.com/arjperez-dev/frontend-poc-arrow and backend-poc-arrow), cited per the course integrity policy.

## Tools with recorded use

| Tool and model | Recorded role |
| --- | --- |
| Claude Opus 5.5 (as reported in AI-001 and AI-002) | Initial analysis, repository scaffold review and tooling |
| OpenAI Codex, GPT-6 | Class-model review, documentation and repository preparation |
| OpenAI Codex (model not recorded) | Final shared gameplay fixes, network wiring integration and AI usage documentation (AI-027) |
| GitHub Copilot SDK (model undisclosed) | Original core prototype, AI-006 |
| Gemini (model not shown by the interface) | Review of the v6.1–v6.3 class model (AI-004) |
| Antigravity (Gemini 4 Neon, High) | Role B localization base (AI-015), rules specification (AI-017), Sort level catalog (AI-018), core slide/merge, TileColor and level builder (AI-023), LevelProgress (AI-024), Hexa Merge rules/spawner/scoring (AI-031), Hexa Sort domain rules/cascade/goals/builder/factory (AI-037), Sort level parser/asset/fallback loaders (AI-038), playable Hexa Sort module and localization keys (AI-039), Sort level selection screen, ViewModel and bundled asset loader (AI-041), Settings screen/controller for mute and live ES/EN language switching (AI-042), Hexa Merge factory and playable UI module (AI-043), real audio manager, platform adapter and bundled WAV assets (AI-044), and Android audio focus/SFX pool/mute-race & Sort `topRun` badge fixes (AI-048) |
| Antigravity (Gemini 4 Carbon, Low) | Role C variant factory, session State machine, gameplay use cases, layered Lines presentation (AI-027), progress/levels/leaderboard ports & use cases (AI-028), account/sync/leaderboard use cases (AI-029), Lines finish/local best-score wiring (AI-035), and suite catalog/outcomes/composition wiring (AI-036) |

Record additional tools when they are actually used. If the interface does not identify the exact model, record that fact.

## Log

| ID | Date | Phase / UC | Tool | Task | Files / PR | % AI in PR |
| --- | --- | --- | --- | --- | --- | --- |
| [AI-001](docs/ai-log/AI-001.md) | 2026-11-10 | Planning | Claude Opus 5.5 | Analysis of the statement, class-diagram review, architecture and weekly plan | docs/ | 0 (no code) |
| [AI-002](docs/ai-log/AI-002.md) | 2026-11-11 | P00 bootstrap | Claude Opus 5.5 | Repository audit against the statement and setup fixes | .github/, .claude/, docs/ | 100 (tooling only) |
| [AI-003](docs/ai-log/AI-003.md) | 2026-11-20 | Design baseline | OpenAI Codex | Final class model and documentation | [Model](docs/diagrams/README.md) | N/A (documentation) |
| [AI-004](docs/ai-log/AI-004.md) | 2026-11-23 | Design baseline v6.3 | Claude Opus 5.5, reviewed with Gemini | Class model v6.3 and complete README diagram | [Model](docs/diagrams/README.md) | N/A (documentation) |
| [AI-005](docs/ai-log/AI-005.md) | 2026-11-24 | Role C / NFR-006 | OpenAI Codex | Implement and test application logging | hexa_application | ~100% of new product code |
| [AI-006](docs/ai-log/AI-006.md) | 2026-11-24 | Core prototype | GitHub Copilot SDK | Original core by Alejandro | [PR #13](https://github.com/hexablock-g5-ucab/hexablock-app/pull/13) | ~100% of original core |
| [AI-007](docs/ai-log/AI-007.md) | 2026-11-25 | Design / UC-001 | OpenAI Codex (GPT-6) | Publish the layered class model | [Model](docs/diagrams/README.md) | N/A (documentation) |
| [AI-008](docs/ai-log/AI-008.md) | 2026-11-25 | Role C / NFR-006 | OpenAI Codex | Typed use-case outcomes and logging | hexa_application | ~100% of changed product code |
| [AI-009](docs/ai-log/AI-009.md) | 2026-11-27 | UC-002 / FR-004 | OpenAI Codex | Define Lines placement and acceptance scenarios | AI-009 | N/A (documentation) |
| [AI-010](docs/ai-log/AI-010.md) | 2026-11-27 | FR-001 | OpenAI Codex | Game selector and Lines navigation | [PR #18](https://github.com/hexablock-g5-ucab/hexablock-app/pull/18) | ~100% of changed product code |
| [AI-011](docs/ai-log/AI-011.md) | 2026-11-28 | Testing guidelines | Claude Opus 5.5 | Port the API testing rules to the app as project rules and agent config | [PR #19](https://github.com/hexablock-g5-ucab/hexablock-app/pull/19) | N/A (documentation), reviewed by Daniel |
| [AI-012](docs/ai-log/AI-012.md) | 2026-11-30 | UC-002 | OpenAI Codex | Integrate Lines clears with the production board | hexa_engine | ~100% of changed product code |
| [AI-013](docs/ai-log/AI-013.md) | 2026-11-30 | FR-014 | OpenAI Codex | Bilingual navigation | [PR #23](https://github.com/hexablock-g5-ucab/hexablock-app/pull/23) | ~100% of changed product code |
| [AI-014](docs/ai-log/AI-014.md) | 2026-11-30 | FR-003 / UC-002 | OpenAI Codex | Correct and publish hexagonal board geometry | hexa_engine | ~100% of product changes |
| [AI-015](docs/ai-log/AI-015.md) | 2026-11-28 | Role B / FR-014 | Antigravity (Gemini 4 Neon, High) | Spanish/English l10n base and ARB tests | [PR #20](https://github.com/hexablock-g5-ucab/hexablock-app/pull/20) | ~100% of handwritten barrel (`l10n.dart`) |
| [AI-016](docs/ai-log/AI-016.md) | 2026-11-30 | Role D / NFR-008 | Claude Opus 5.5 | Seeded generator and piece source, test-first, based on Alejandro's first iteration (56668ca, PR #13, AI-006) | hexa_engine, [PR #26](https://github.com/hexablock-g5-ucab/hexablock-app/pull/26) | ~100% of new product code (~110 lines) |
| [AI-017](docs/ai-log/AI-017.md) | 2026-11-28 | Role B / FR-008 | Antigravity (Gemini 4 Neon, High) | Game rules and boundary cases specification | [PR #22](https://github.com/hexablock-g5-ucab/hexablock-app/pull/22) | N/A (documentation) |
| [AI-018](docs/ai-log/AI-018.md) | 2026-11-28 | Role B / FR-007, FR-018 | Antigravity (Gemini 4 Neon, High) | Sort level schema v6.3 and 10 JSON levels | [PR #27](https://github.com/hexablock-g5-ucab/hexablock-app/pull/27) | ~100% of fixtures and tests |
| [AI-019](docs/ai-log/AI-019.md) | 2026-12-01 | UC-002 | OpenAI Codex | Place a tray piece, resolve lines and check remaining moves | hexa_engine | ~100% of changed product code |
| [AI-020](docs/ai-log/AI-020.md) | 2026-12-01 | Role D / FR-003 | Claude Opus 5.5 | Pieces, scoring and the generic game engine, test-first, based on Alejandro's first iteration (56668ca, PR #13, AI-006) | hexa_engine, [PR #29](https://github.com/hexablock-g5-ucab/hexablock-app/pull/29) | ~100% of new product code (~368 lines) |
| [AI-021](docs/ai-log/AI-021.md) | 2026-12-01 | Role D / FR-011 | Claude Opus 5.5 | Undo and generic progress, test-first, based on Alejandro's first iteration (56668ca, PR #13, AI-006) | hexa_engine, [PR #30](https://github.com/hexablock-g5-ucab/hexablock-app/pull/30), stacked on #29 | ~100% of new product code (~381 lines) |
| [AI-022](docs/ai-log/AI-022.md) | 2026-12-01 | UC-002 | OpenAI Codex | Playable Lines screen and turn scoring | Flutter and hexa_engine | ~100% of changed product code |
| [AI-023](docs/ai-log/AI-023.md) | 2026-12-02 | Role B / UC-001, FR-004, FR-005, FR-007 | Antigravity (Gemini 4 Neon, High) | `Mergeable`, `SlideMergeResolver`, `TileColor` and `ILevelBuilder`, test-first (based on `56668ca`, PR #13, AI-006) | hexa_engine, [PR #32](https://github.com/hexablock-g5-ucab/hexablock-app/pull/32) | ~100% of new product code (~107 lines) |
| [AI-024](docs/ai-log/AI-024.md) | 2026-12-02 | Role B / FR-002, FR-012 | Antigravity (Gemini 4 Neon, High) | `LevelProgress` with zero-padded unlocks and atomic `restore`, test-first (based on `56668ca`, PR #13, AI-006) | hexa_engine, [PR #39](https://github.com/hexablock-g5-ucab/hexablock-app/pull/39) | ~100% of new product code (~112 lines) |
| [AI-025](docs/ai-log/AI-025.md) | 2026-12-02 | Role D / UC-003, FR-015, FR-016 | Claude Opus 5.5 | Sign-in, session store and progress sync gateway, test-first | hexa_application, hexa_infrastructure, [PR #33](https://github.com/hexablock-g5-ucab/hexablock-app/pull/33) | ~100% of new product code (~416 lines) |
| [AI-026](docs/ai-log/AI-026.md) | 2026-12-02 | Role D / UC-003, FR-015, FR-016 | Claude Opus 5.5 | Keystore session storage and network composition in the app, test-first | app, [PR #35](https://github.com/hexablock-g5-ucab/hexablock-app/pull/35), stacked on #33 | ~100% of new product code (~111 lines) |
| [AI-027](docs/ai-log/AI-027.md) | 2026-12-02 | Role C / UC-002, FR-003, FR-004, NFR-004–006 | Antigravity (Gemini 4 Carbon, Low), OpenAI Codex (model not recorded) | `GameSetup`, `GameVariantFactory`, `HexaLinesFactory`, `LinesComboScoring` + `LinesStreakBonus`, `GameSession` (State), `StartGameUseCase` / `ApplyMoveUseCase` / `UndoMoveUseCase` with `LoggingUseCase`, and layered `GameScreen` / `GameViewModel` / `HexaLinesModule` (based on `56668ca`, AI-006) | hexa_engine, hexa_application, hexa_infrastructure, app, [PR #36](https://github.com/hexablock-g5-ucab/hexablock-app/pull/36) | ~100% of new product code (~740 lines) |
| [AI-028](docs/ai-log/AI-028.md) | 2026-12-02 | Role C / UC-004, FR-002, FR-012, FR-017, FR-018 | Antigravity (Gemini 4 Carbon, Low) | `IProgressRepository`, `ILevelSource`, `IScoreQueue` (`QueueId`, `ScoreEntry`, `QueuedScore`), `ILeaderboardGateway` (`LeaderboardQuery`, `Leaderboard`, `LeaderboardEntry`), `SaveProgressUseCase` and `LoadLevelsUseCase`, test-first | hexa_application, [PR #37](https://github.com/hexablock-g5-ucab/hexablock-app/pull/37) | ~100% of new product code (~215 lines) |
| [AI-029](docs/ai-log/AI-029.md) | 2026-12-03 | Role C / UC-003, UC-005, FR-015–017 | Antigravity (Gemini 4 Carbon, Low) | `LoginUseCase`, `RegisterUseCase`, `SyncProgressUseCase`, `SyncLeaderboardUseCase` and `GetLeaderboardUseCase`, test-first | hexa_application, [PR #38](https://github.com/hexablock-g5-ucab/hexablock-app/pull/38) | ~100% of new product code (~165 lines) |
| [AI-030](docs/ai-log/AI-030.md) | 2026-12-03 | UC-004, UC-005 | OpenAI Codex (GPT-6.2 Sol) | Preserve progress across overlapping saves and sync, and propagate queue acknowledgement failures | hexa_application, [PR #38](https://github.com/hexablock-g5-ucab/hexablock-app/pull/38) | ~100% of changed product code |
| [AI-031](docs/ai-log/AI-031.md) | 2026-12-03 | Role B / UC-001, FR-005, FR-008, FR-011 | Antigravity (Gemini 4 Neon, High) | Hexa Merge domain rules, `MergeTile`, `TileSpawner`, `MergeState` and `MergeSumScoring`, test-first | hexa_engine, [PR #40](https://github.com/hexablock-g5-ucab/hexablock-app/pull/40) | ~100% of new product code (~258 lines) |
| [AI-032](docs/ai-log/AI-032.md) | 2026-12-03 | Role D / UC-004, UC-005, FR-012, FR-017 | Claude Opus 5.5 | `AppDatabase`, `DriftProgressRepository`, `DriftScoreQueue` and `PersistenceComposition` on drift and SQLite, test-first ([ADR-0006](docs/adr/0006-drift-local-database.md)) | hexa_infrastructure, app, [PR #41](https://github.com/hexablock-g5-ucab/hexablock-app/pull/41) | ~100% of new product code (~274 lines) |
| [AI-033](docs/ai-log/AI-033.md) | 2026-12-03 | Role D / UC-003, FR-016, FR-017, FR-018 | Claude Opus 5.5 | `DioApiGateway` leaderboard endpoints, `RemoteLevelSource` and level completions sent in the API `levels` field (fixes completions lost across devices and the fresh-install Sort save), test-first | hexa_infrastructure, app, [PR #42](https://github.com/hexablock-g5-ucab/hexablock-app/pull/42) | ~100% of new product code (~390 lines) |
| [AI-034](docs/ai-log/AI-034.md) | 2026-12-03 | Role D / UC-003, FR-015 | Claude Opus 5.5 | Sign-in and registration screens with `SignInViewModel`, `RegisterViewModel`, `AuthInputRules` and `AuthComposition`, progress sync after sign-in, test-first | app, [PR #45](https://github.com/hexablock-g5-ucab/hexablock-app/pull/45) | ~100% of new product code (~901 lines) |
| [AI-035](docs/ai-log/AI-035.md) | 2026-12-03 | Role C / UC-002, UC-004, FR-004, FR-009, FR-012, FR-017 | Antigravity (Gemini 4 Carbon, Low) | Wire terminal match `GameResult` to `SaveProgressUseCase` (`LoggingUseCase`) with single-save + queue-retry guards and display Lines best score on Home | hexa_infrastructure, app, [PR #43](https://github.com/hexablock-g5-ucab/hexablock-app/pull/43) | ~100% of changed product code (~195 lines) |
| [AI-036](docs/ai-log/AI-036.md) | 2026-12-03 | Role C / UC-001–005, FR-001–003, FR-009, FR-013–017 | Antigravity (Gemini 4 Carbon, Low) | Catalog-driven `HomeScreen`, route slots (levels, Settings, Auth, Leaderboard), gameplay and suite use-case logging + shared `AudioManager` in `AppProviders`, and diagonal/vertical board swipe priority in `GameScreen` | hexa_infrastructure, app, [PR #44](https://github.com/hexablock-g5-ucab/hexablock-app/pull/44) | ~100% of changed product code (~290 lines) |
| [AI-037](docs/ai-log/AI-037.md) | 2026-12-03 | Role B / FR-007, FR-008, FR-012 | Antigravity (Gemini 4 Neon, High) | Hexa Sort domain rules (`ColorStack`, `CascadeTransferResolver`, `ILevelGoal`, `TimeTiers`, `SortGoalScoring`, `HexaSortRules`, `SortLevelBuilder`, `HexaSortFactory`), test-first | hexa_engine, [PR #46](https://github.com/hexablock-g5-ucab/hexablock-app/pull/46) | ~100% of new product code (~701 lines) |
| [AI-038](docs/ai-log/AI-038.md) | 2026-12-03 | Role B / FR-007, FR-018 | Antigravity (Gemini 4 Neon, High) | `SortLevelParser`, `ILevelAssetLoader`, `AssetLevelSource` and `FallbackLevelSource`, test-first | hexa_infrastructure, [PR #47](https://github.com/hexablock-g5-ucab/hexablock-app/pull/47) | ~100% of new product code (~202 lines) |
| [AI-039](docs/ai-log/AI-039.md) | 2026-12-03 | Role B / FR-007, FR-008, FR-014 | Antigravity (Gemini 4 Neon, High) | `HexaSortModule`, `SortCellRenderer`, `SortMoveInput`, `SortPalette` and Sort localization keys, test-first | app, [PR #48](https://github.com/hexablock-g5-ucab/hexablock-app/pull/48), stacked on #47 | ~100% of new hand-authored product code (~390 Dart + ~56 ARB lines) |
| [AI-040](docs/ai-log/AI-040.md) | 2026-12-04 | Role D / UC-005, FR-017 | Claude Opus 5.5 | Leaderboard screen with `LeaderboardViewModel` and `LeaderboardComposition` (one tab per game, Sort level chips from the caller, loading, empty, error and retry states), test-first | app, [PR #49](https://github.com/hexablock-g5-ucab/hexablock-app/pull/49) | ~100% of new product code (~600 lines) |
| [AI-041](docs/ai-log/AI-041.md) | 2026-12-04 | Role B / FR-002, FR-007, FR-012, FR-018 | Antigravity (Gemini 4 Neon, High) | `FlutterLevelAssetLoader`, `SortLevelsViewModel`, `SortLevelsScreen`, bundled Sort assets and l10n keys, test-first | app, [PR #50](https://github.com/hexablock-g5-ucab/hexablock-app/pull/50), stacked on #48 | ~100% of new hand-authored product code (~383 Dart + ~16 ARB lines) |
| [AI-042](docs/ai-log/AI-042.md) | 2026-12-05 | Role B / FR-013, FR-014 | Antigravity (Gemini 4 Neon, High) | `SettingsController`, `SettingsScreen` and Settings audio/language l10n keys, test-first | app, [PR #51](https://github.com/hexablock-g5-ucab/hexablock-app/pull/51) | ~100% of new hand-authored product code (~151 Dart + ~12 ARB lines) |
| [AI-043](docs/ai-log/AI-043.md) | 2026-12-05 | Role B / UC-001, FR-005, FR-006, FR-011, FR-014 | Antigravity (Gemini 4 Neon, High) | `HexaMergeFactory`, `HexaMergeModule`, `MergeCellRenderer`, `MergeMoveInput`, `MergePalette`, Option B `RULES.md` §4 alignment and Merge localization keys, test-first | hexa_engine, app, [PR #52](https://github.com/hexablock-g5-ucab/hexablock-app/pull/52) | ~100% of new hand-authored product code (430 Dart + 52 ARB lines) |
| [AI-044](docs/ai-log/AI-044.md) | 2026-12-06 | Role B / FR-013 | Antigravity (Gemini 4 Neon, High) | `ISoundPlayer`, `NoOpSoundPlayer`, `AudioManager` in `hexa_infrastructure`, `FlutterSoundPlayer` (`audioplayers`, [ADR-0007](docs/adr/0007-audioplayers-sound-adapter.md)) and 11 bundled WAV assets, test-first | hexa_infrastructure, app, [PR #54](https://github.com/hexablock-g5-ucab/hexablock-app/pull/54) | ~100% of new hand-authored product code (218 Dart lines + 11 WAV assets) |
| [AI-045](docs/ai-log/AI-045.md) | 2026-12-06 | Suite integration / UC-001–005 | OpenAI Codex | Compose Sort, Merge, Settings and Ranking; test Home navigation and level fallback | app, [PR #55](https://github.com/hexablock-g5-ucab/hexablock-app/pull/55) | AI-assisted composition and tests |
| [AI-046](docs/ai-log/AI-046.md) | 2026-12-07 | UC-005, FR-017 | OpenAI Codex | Connect app triggers to the leaderboard outbox and continue after invalid scores | app and hexa_application, [PR #56](https://github.com/hexablock-g5-ucab/hexablock-app/pull/56) | AI-assisted implementation and tests |
| [AI-048](docs/ai-log/AI-048.md) | 2026-12-07 | Role B / FR-007, FR-013 | Antigravity (Gemini 4 Neon, High) | `AudioManager` music queue & `ScoreChanged` skip, `FlutterSoundPlayer` `AndroidAudioFocus.none` SFX pool (`PlayerMode.mediaPlayer`), `SortCellRenderer` `topRun` badge and `GoalReached` sound mapping, test-first | hexa_infrastructure, app, [PR #58](https://github.com/hexablock-g5-ucab/hexablock-app/pull/58) (`AI-045`–`AI-047` reserved by PRs #55–#57) | ~100% of changed hand-authored product code |

## Entry template (copy to `docs/ai-log/AI-xxx.md`)

- Date:
- AI tool / model:
- Role of the tool:
- Task or problem addressed (UC / FR ids):
- Prompt (literal or faithful paraphrase):
- Result obtained:
- Modifications made by the team:
- Lessons learned:
- Limitations / errors found and how we detected them:
- Approximate percentage of AI-assisted code in the PR:
- Critical reflection:

## Critical evaluation

Estimate the share of AI-assisted product code at PR review. For each code PR record the affected files, approximate assisted lines and total product lines added or materially changed. Aggregate the numerator and denominator with the same convention. Exclude generated platform files, lockfiles and documentation. Commit trailers identify assisted work but do not measure its volume.

AI-001 and AI-002 contain historical estimates and unfinished human reflections. Confirm those entries with their authors. The overall product-code estimate will be meaningful once reviewed game features land. AI-003 records a concrete design correction and separates the team's input from the assistant's output.
