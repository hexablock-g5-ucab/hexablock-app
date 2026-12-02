---
name: improvement_log
type: metrics
---
# Improvement Log

Raw material for the "critical evaluation" section of `AI_USAGE.md`.

| Date | Phase | Model | What worked | What didn't | Adjustment for next time |
| --- | --- | --- | --- | --- | --- |
| 2026-11-28 | P01-b l10n base | Gemini 4 Neon (High) | Phase 1 caught Flutter 3.50 `material_ui` delegate mismatch and `synthetic-package` removal before coding | Initial `flutter analyze` flagged `deprecated_member_use` in `gen-l10n` output until `header:` was added in `l10n.yaml` | Check generated file warnings against `flutter analyze` immediately after codegen |
| 2026-11-28 | P02-b rules doc | Gemini 4 Neon (High) | Independent reviewer cross-checked `RULES.md` against `01-core.mmd` and `03-application.mmd` and caught Merge `GoalReached` vs `GameOutcome.ongoing` | Initial draft left Sort cascade queue order and 3+ line combo formula implicit | Always cross-check variant docs against `01-core.mmd` and `03-application.mmd` before closing Phase 1 |
| 2026-11-28 | P03-b sort levels json | Gemini 4 Neon (High) | Cross-checking `hexablock-api` PR #20 caught `schemas/level.schema.json` drift (`goal` oneOf vs legacy `goals`) before authoring 10 JSONs | Initial test placed `expect` calls inside `// Act` and hardcoded `radius == 2` | Always collect values in `// Act` and validate against full schema constraints in `// Assert` |
| 2026-12-01 | UC-002 placement | OpenAI Codex (GPT-6) | A single placement entry point exposes board, tray and clearing outcomes | Engine turn orchestration is still in the prototype | Bind the injected draws to the accepted turn RNG when integrating |
| 2026-12-02 | P04-b core merge resolver | Gemini 4 Neon (High) | Mutation testing caught that `2, 2, 4` slid east did not exercise `!mergedAt.contains(next)` because the `4` was ahead of the merging pair | Initial mutation pass let `M3` survive until adding `4, 2, 2` slid east (trailing tile colliding with newly merged cell) | Verify both leading-pair and trailing-tile collision cases in slide/cascade mutation checks |
