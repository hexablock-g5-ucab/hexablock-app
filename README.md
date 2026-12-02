# HexaBlock Suite · mobile game

![Client CI](https://github.com/hexablock-g5-ucab/hexablock-app/actions/workflows/ci.yml/badge.svg)
![Test suites](https://img.shields.io/badge/tests-engine%20%7C%20widget-blue)
![License](https://img.shields.io/badge/license-MIT-green)

HexaBlock is a Flutter puzzle suite designed around one hexagonal board and turn engine. **Lines** clears rows on three axes, **Sort** transfers coloured chips between stacks, and **Merge** slides number tiles in six directions.

**Development status.** Lines is playable offline from the game selector and keeps its best completed score on Android. The selector, guide and match follow the device language (Spanish or English, with English as the fallback). Sort and Merge are listed as upcoming. [Assessment scope](docs/specs/requirements.md) · [Backend](https://github.com/hexablock-g5-ucab/hexablock-api)

## Getting started

Use Flutter stable with Dart 3.14 or a compatible later Dart 3 release, Node.js with npm for Git hooks, and an emulator or connected device. From the client checkout:

```sh
npm ci
flutter pub get
cd app
flutter run
```

## Architecture

The engine owns geometry and game rules. Application use cases coordinate sessions and declare ports. Adapters translate storage, network data and gestures. The Flutter app wires these components together.

![Clean Architecture layers and inward dependencies](docs/diagrams/clean-architecture.png)

[Editable source](docs/diagrams/clean-architecture.mmd)

[Hexa Lines placement and acceptance examples](docs/specs/use-cases/UC-002-lines-placement.md)

## Lines

After a placement, `LineClearResolver.fullLines(board)` finds complete lines across the three axes. Pass those lines to `clear` to remove their union and preserve the previous board. See [UC-002](docs/specs/use-cases/UC-002-lines-placement.md).

On Android, open **Hexa Lines → Play** to see the device's best score. At defeat, the app keeps the higher of the final score and the saved record. To verify the record, finish a match in airplane mode, fully close and reopen the app, then finish a lower-scoring match and confirm the record remains. If storage cannot be accessed, the match still works and the record action can be retried.

## Generic engine

Import `package:hexa_engine/hexa_engine.dart` for axial coordinates, hexagonal shapes and the immutable board. A radius-four board has 61 playable cells. Positive rotation steps turn clockwise in the pointy-top layout, and board rings are clipped at the edge.

| Variant | Cell | Move | State | Piece source produces |
| --- | --- | --- | --- | --- |
| Lines | TileColor | PlacePiece | LinesState | `Piece<TileColor>` |
| Sort | ColorStack | PlaceStack | SortState | ColorStack |
| Merge | MergeTile | Slide | MergeState | MergeTile |

An absent board entry represents an empty cell, so `TCell extends Object`. The bound `TState extends GameState<TCell>` gives the engine access to its typed board. A fourth factory parameter, `TPiece`, ties the source to its rules. Only the slide resolver requires `T extends Mergeable<T>`. [Extension walkthrough](docs/EXTENSIBILITY.md)

## Class model

The four-layer design covers 178 classes and 384 relationships. Yellow identifies domain classes, purple application, green interfaces and blue infrastructure.

[![Complete layered class diagram. Open the vector PDF](docs/diagrams/class-diagram-app-preview.png)](docs/diagrams/class-diagram-app.pdf)

**[Open the complete class diagram (PDF)](docs/diagrams/class-diagram-app.pdf)** · [Interactive HTML](docs/diagrams/class-diagram-app.html) · [Model guide](docs/diagrams/README.md)

Download the HTML from GitHub and open it locally to search classes, inspect members and follow relationships. The first PDF page contains the whole model; the following pages index relationships by source class.

## Design patterns, SOLID and AOP

Abstract Factory assembles compatible families. Strategy selects rules and scoring. Template Method defines a common turn sequence. Observer distributes game events. Command encapsulates a move. Merge keeps one accepted history entry with the snapshots used by Memento. A Decorator around the use case records operation, outcome and duration. The [class model](docs/diagrams/README.md) identifies the participants.

| Principle | Design example | Acceptance check |
| --- | --- | --- |
| SRP | HexGeometry owns traversal; LinesComboScoring owns points | Scoring changes independently of traversal |
| OCP | GameModule supplies a variant's collaborators | Register a test module against the existing engine |
| LSP | All rules observe the same turn contract | An invalid move preserves the snapshot and score |
| ISP | IUndoable is a capability of the Merge engine | Lines and Sort run without undo |
| DIP | LoadLevelsUseCase takes ILevelSource | Run the use case with an in-memory source |

The [engine architecture test](packages/hexa_engine/test/architecture_test.dart) currently checks dependency boundaries. Each implementation PR should link its source and executable evidence here.

### Application logging (NFR-006)

Every application operation can implement [UseCase](packages/hexa_application/lib/src/use_cases/use_case.dart).
At the composition root, wrap that operation once, for example:

```dart
final tracedMove = LoggingUseCase('apply_move', applyMove, logger);
await tracedMove.execute(request);
```

The [decorator](packages/hexa_application/lib/src/aspects/logging_use_case.dart) records entry, outcome
and elapsed milliseconds through an injected [ILogger](packages/hexa_application/lib/src/ports/logger.dart)
port. Each call returns a `Future<Result<O, AppFailure>>`. A returned `Failure` is logged as a
failed outcome and forwarded unchanged. Unexpected exceptions are logged by type and rethrown
with their original stack trace. Request values, results and exception messages
stay out of the log. The first gameplay use case can reuse this wrapper when wired into the app.
[Application tests](packages/hexa_application/test/logging_use_case_test.dart) exercise the public package API.

## Running tests

From the workspace root, check the format and analyze:

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
```

Then run `dart test` in every package under `packages/` that has a `test/` folder, and `flutter test` in `app/`.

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

Good tests protect against regressions, resist refactoring, give fast feedback and stay maintainable.
Tests reach use cases and policies through a Testing API in each package's `test/testing_api/`, with test data from Object Mothers in `test/mothers/`.
The [testing rules](harness/rules/testing.md) are the single source for humans and agents.

[CI](.github/workflows/ci.yml) also discovers package test directories. The [release workflow](.github/workflows/release.yml) builds an APK for version tags.

## AI usage, contributing and license

Record significant assistance in [AI_USAGE.md](AI_USAGE.md). Follow [CONTRIBUTING.md](CONTRIBUTING.md) for English Conventional Commits, branches, CI and review. [MIT license](LICENSE).

[Variant extension diagram](docs/diagrams/extensibility.png)
