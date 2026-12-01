---
name: improvement_log
type: metrics
---
# Improvement Log

Raw material for the "critical evaluation" section of `AI_USAGE.md`.

| Date | Phase | Model | What worked | What didn't | Adjustment for next time |
| --- | --- | --- | --- | --- | --- |
| 2026-11-28 | P01-b l10n base | Gemini 4 Neon (High) | Phase 1 caught Flutter 3.50 `material_ui` delegate mismatch and `synthetic-package` removal before coding | Initial `flutter analyze` flagged `deprecated_member_use` in `gen-l10n` output until `header:` was added in `l10n.yaml` | Check generated file warnings against `flutter analyze` immediately after codegen |
