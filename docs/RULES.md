# Game Rules & Edge Cases

Canonical specification of gameplay, scoring, win/loss conditions, and boundary cases for the three assessed **HexaBlock Suite** variants. Used as the baseline for domain implementation (`packages/hexa_engine/lib/src/variants/`) and deterministic unit testing.

See also: [Requirements Catalog](specs/requirements.md) · [Extensibility Guide](EXTENSIBILITY.md)

---

## 1. Frozen Scope & Shared Engine Invariants (v6.3)

- **Assessed variants:** `hexa-lines`, `hexa-sort`, and `hexa-merge`.
- **Retired scope (never implement or reference in code):**
  - **Hexa Fit** was removed from assessment.
  - **No mid-game save/resume:** unfinished board persistence (`saved_games`, `ISavedGameStore`, `IStateSerializer`) was removed.
  - **No stars in Hexa Sort:** Sort tracks completed levels, score, and time bonus only.
- **Shared engine contracts:**
  - Every `GameState<TCell>` is immutable and carries both `board` (`HexBoard<TCell>`) and `random` (`IRandom` with reproducible seed + cursor).
  - Rejected moves (`MoveRejected`) leave board, score, history, and `IRandom` state completely unchanged.
  - Wall-clock time never enters `hexa_engine`; timing enters explicitly as move data (e.g., `PlaceStack.at`) from an injected `IClock` in the application layer so domain tests stay deterministic.
  - Undo/redo capabilities are segregated (`IUndoable`, `IRedoable`); only Merge's engine (`UndoableGameEngine`, `capacity: 1`) implements `IUndoable` (with Merge-specific usage limits enforced outside `hexa_engine/core` and outside `MergeState` snapshots).

---

## 2. Hexa Sort (`hexa-sort`)

Model reference: [Class Model — Sort](diagrams/README.md#design-contracts).

- **Board & types:** `HexagonShape(radius: 2)` (19 cells). `TCell = ColorStack` (bottom-to-top immutable list of `TileColor`), `TMove = PlaceStack(trayIndex, coord, at)`, `TState = SortState`. Levels start with an empty board unless a level's `spec` provides initial stacks; valid initial/generated stacks always have `< 10` chips in their top run.
- **Tray & refill:** The tray offers **3 stacks** and refills all 3 slots at once only after all 3 stacks have been placed.
- **Placement:** A stack may be placed onto any empty board cell. Placing on an occupied cell or from an empty tray slot emits `MoveRejected`.
- **Transfer direction (`CascadeTransferResolver` + `ITransferDirectionPolicy`):**
  - Adjacent stacks sharing the same `topColor` transfer chips of that top color run from the stack with **fewer** chips of that color to the stack with **more**.
  - **Tie-breaker (`ExistingToPlacedPolicy`):** When both adjacent stacks have the same `topRun` count for the matching color, if one stack is `placedAt`, the **existing** stack transfers into `placedAt`. If neither is `placedAt` during a later cascade step, the clockwise neighbor transfers into the currently scanned stack.
- **Partial transfer:** Only the chips needed for the destination top run to reach **10** are transferred (`min(from.topRun, 10 - to.topRun)`). Any surplus remains in the source stack. If the sum is under 10, the entire top run transfers.
- **Complete 10 (`StackCompleted`):** When a stack's `topRun` reaches **10**, the **entire stack** is removed from the board — including any chips of other colors underneath. Every removed chip (of all colors in that stack) increments `SortState.cleared` by color and counts toward goals and score.
- **Clockwise neighbor scan:** Neighbors are always inspected in a fixed **clockwise** order starting from `northEast`:
  `northEast → east → southEast → southWest → west → northWest`.
  *(Implementation note: the core `HexDirection` enum is ordered counter-clockwise, so `CascadeTransferResolver` must keep an explicit clockwise list.)*
- **Cascade loop:** `CascadeTransferResolver` maintains a FIFO queue initialized with `placedAt`, scanning each queued coordinate's 6 neighbors in clockwise order (emitting `StackTransferred` / `StackCompleted`). After each transfer, modified coordinates (`to`, then `from` if non-empty) are re-enqueued if not already queued, continuing until the queue empties (even after a stack clears). Emptying a stack frees its cell.
- **Level goals (`ILevelGoal`):** Each level defines **one** goal in its JSON `spec`:
  - `ScoreGoal` (early levels): reach at least `target` points via `SortState.points` (excluding post-victory `TimeTiers` bonus).
  - `ColorsClearedGoal` (advanced levels): clear at least the required chip counts per `TileColor`.
- **Scoring (`SortGoalScoring` & `TimeTiers`) & progress:**
  - **10 points** per cleared chip (`10 × chipsCleared`).
  - **Streak bonus (`×2`):** if `lastClearAt != null` and `move.at - lastClearAt < 10s`, that clear's points double (`×2`); `lastClearAt` updates to `move.at` on every clear (so consecutive clears `< 10s` apart, including multiple clears in one cascade, chain the `×2` window).
  - **Completion time bonus (`TimeTiers`):** added by `SortGoalScoring` only when `goal.isMet(state)` (`<= 1 min: +100`, `<= 2.5 min: +50`, `<= 5 min: +10`, `> 5 min: +0`).
  - **No stars:** Progress records completed levels (`LevelProgress`) and best score/elapsed metadata only.
- **Victory & defeat priority:** `goal.isMet(state)` is evaluated before defeat — if placing on the last free cell triggers a cascade that meets the goal, the outcome is `victory`. Defeat triggers when no free cells remain on the board while the tray still holds at least one stack and `goal.isMet` is false.

---

## 3. Hexa Lines (`hexa-lines`)

Model reference: [Class Model — Lines](diagrams/README.md#design-contracts) · [UC-002](specs/use-cases/UC-002-lines-placement.md).

- **Board & types:** `HexagonShape(radius: 4)` (61 cells; 27 lines total — 9 per axis `q`, `r`, `s`). `TCell = TileColor`, `TMove = PlacePiece(trayIndex, anchor, rotation)`, `TState = LinesState`.
- **Tray, catalog & rotation:** Offers **3 pieces** from `PolyhexCatalog` (1 to 5 cells, equiprobable). Players may rotate a piece in 60° steps (`0..5`, via `HexGeometry.rotate`) before placement. Tray refills completely once all 3 pieces are placed.
- **Rejected placements:** An empty tray slot, invalid rotation, out-of-bounds cell, or occupied cell emits `MoveRejected` and leaves board, tray, score, streak, and `IRandom` unchanged.
- **Line clearing (`LineClearResolver`):**
  - Any full line across `q`, `r`, or `s` clears **regardless of chip color**.
  - All full lines produced by a placement are collected before removal; intersecting lines clear their union (each shared cell is removed **once**).
  - Clearing two or more intersecting lines in one turn counts as multiple lines for the combo multiplier, while advancing `LinesState.streak` **once per turn**.
- **Scoring (`LinesComboScoring` + `LinesStreakBonus`):**
  - **Base points, line bonus, combo base & rounding (Pending team agreement):** The class model defines `perCell = 10` and a `×1.5` multi-line combo, but whether `perCell` applies to placed cells (with a provisional line bonus) or unique cleared cells — plus the combo base and rounding order — is tracked in [UC-002 Open questions](specs/use-cases/UC-002-lines-placement.md#open-questions). Do not hardcode score assertions until `UC-002` is approved.
  - **Mandatory streak multiplier (`LinesStreakBonus`, BR-002-3):** consecutive turns that clear at least one line multiply the turn's score starting on the **4th consecutive clearing turn**:
    `turns 1–3 → ×1`, `turn 4 → ×2`, `turn 5 → ×4`, `turn 6+ → ×5`.
  - Any accepted placement that clears zero lines resets `streak` to `0` (the next clearing turn starts at `streak = 1`, `×1`).
- **Victory & defeat:** Endless high-score mode (`HighScoreProgress`, no victory state). Defeat triggers when, after placement/refill, none of the remaining tray pieces fits at any valid board coordinate in any of the 6 rotations.

---

## 4. Hexa Merge (`hexa-merge`)

Model reference: [Class Model — Merge](diagrams/README.md#design-contracts) · [UC-001](specs/use-cases/UC-001-hexa-merge-slide.md).

- **Board & types:** `HexagonShape(radius: 2)` (19 cells). `TCell = MergeTile` (powers of 2 implementing `Mergeable<MergeTile>`), `TMove = Slide(direction)`, `TState = MergeState`. Each game starts with **2 tiles** spawned via `TileSpawner` (`2` or `4` at initial 90% / 10% weights) on distinct seeded free cells.
- **Slide & merge (`SlideMergeResolver`):**
  - Sliding shifts every tile as far as possible along `direction` toward the target edge.
  - **Single merge per tile per slide:** `2, 2, 4` collapses to `4, 4` (not `8`); `4, 4, 8` collapses to `8, 8`.
  - **Three equal tiles:** merges the pair closest to the target edge first (`2, 2, 2` collapses to `4, 2`).
- **No-op slide rejection:** If a slide neither moves any tile nor merges any pair, it is rejected (`MoveRejected`): it does not count as a turn, spawns no tile, and leaves score, history, and `IRandom` untouched.
- **Tile spawning (`TileSpawner`):**
  - Spawns only **`2` or `4`** on a random free cell after each accepted slide.
  - Initial probability is **90% (`2`) / 10% (`4`)**. Each new maximum tile reached from `8` onward increases `pFour` by **+5 percentage points**, capped at **40%**:
    `pFour = min(0.40, 0.10 + 0.05 * max(0, log2(maxOnBoard).floor() - 2))` (`8 → 0.15`, `16 → 0.20`, …, `256+ → 0.40`).
- **Victory (`GoalReached`) vs `GameOutcome`:**
  - Reaching the target tile (`2048`) sets `MergeState.targetReached = true` and emits `TargetReached` (`GoalReached`) **once**, while `HexaMergeRules.evaluate(state)` keeps returning `GameOutcome.ongoing` (unless no valid moves remain, in which case `GameOutcome.defeat` applies).
  - `GameSession` handles `GoalReached` in `ResolvingState` by entering `VictoryState`, allowing the player to finish or call `VictoryState.onContinue()` to keep playing endlessly for a higher record (`HighScoreProgress`). *(Note: `UC-001` draft line 24's `outcome victory` is superseded by this v6.3 `GoalReached` + `ongoing` design.)*
- **Scoring (`MergeSumScoring`):** Sum of the values produced by each merge in the turn. **No streak** multiplier.
- **Undo (`UndoableGameEngine` + variant limits):**
  - Core `UndoableGameEngine` enforces **1-move undo** (`capacity: 1`, cannot chain two consecutive undos).
  - Merge allows a maximum of **3 undos per game**, unlocked once **5 accepted moves** have occurred (`acceptedMoves >= 5`). `undosUsed` is tracked outside `MergeState` so `undo()` never restores spent undo charges; if undoing the 5th move drops `acceptedMoves` to 4, one more accepted move is required before the next undo unlocks.
  - Undoing deducts the points earned on that move and restores the exact previous snapshot including `IRandom` (`seed` + `cursor`), so replaying the same slide reproduces the exact same spawned tile and coordinate.
- **Defeat:** The board is full and none of the 6 directions produces a valid move or merge.

---

## 5. High-Risk Edge Cases for Unit Testing

| Variant | Scenario | Expected Deterministic Outcome |
| --- | --- | --- |
| **Sort** | Stack with 5 red meets neighbor with 7 red | 3 red chips transfer; destination hits 10 and entire stack clears; 2 red remain in source |
| **Sort** | Tie: existing 3 blue vs newly placed 3 blue | Existing stack transfers into newly placed stack (`ExistingToPlacedPolicy`) |
| **Sort** | Stack hits 10 red on top of 2 green chips | All 12 chips are removed; `cleared` records `+10 red, +2 green` |
| **Sort** | Multi-neighbor cascade after a stack clears | FIFO queue re-scans modified stacks' neighbors clockwise (`NE → E → SE → SW → W → NW`) |
| **Lines** | Piece closes 2 intersecting lines (`q` and `r`) | Shared cell removed once; multi-line `×1.5` combo applies (exact scoring formula pending `UC-002`); `streak` advances `+1` |
| **Lines** | Consecutive clearing turns 3, 4, 5, 6, then dry turn | Streak multipliers: `×1` (turn 3), `×2` (4), `×4` (5), `×5` (6); dry turn resets `streak = 0` (`×1` next clear) |
| **Merge** | Line of `2, 2, 4` slid toward `4` vs `2, 2, 2` | `2, 2, 4 → 4, 4`; `2, 2, 2 → 4, 2` (edge pair merges first) |
| **Merge** | Reach `2048` vs Slide → Undo → Repeat (fixed seed) | Emits `TargetReached` once while `evaluate()` stays `ongoing`; undo restores score + `IRandom` cursor for identical replay |
