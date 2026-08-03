# Evidence Levels Policy (spec §4)

L0–L5 are evidence CLASSES (nature of evidence), NOT a confidence ladder.

## Recording

Evidence is recorded as a SET:
```yaml
evidence_profile: [L0, L1, L3]
```

NEVER as `highest_level: L3`. Candidate promotion uses "required set satisfied",
never `level >= Lx`.

## Limits

- CodeQL: max L1–L3 directly; cannot alone prove "this is a vulnerability"
- fuzz crash: L5 behavior proof, but no root-cause explanation, no seed-correlation
- Field mutation query without authority bridge: exploratory L1 only
- L3 global flow on wrong source/sink < accurate L1 structural fact
