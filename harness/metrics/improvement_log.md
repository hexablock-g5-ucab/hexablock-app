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
