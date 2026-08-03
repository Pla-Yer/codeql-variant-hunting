# Acceptance Gates Policy (spec §7)

Two keys, both must pass for candidate promotion.

## Key A: Experimental validity (machine-checkable)
- Version, inputs, command, reproducible result
- Positive anchors hit, safe contrasts not hit
- Coverage boundaries, result deltas
- CodeQL official tests support Key A only

## Key B: Semantic validity (independent judgment)
- Query implements literal claim
- Guard truly effective (controls sink, checked-ID == sink-ID)
- Shared safety invariant with seed
- Semantic bridge exists (L4)
- Credible reachability
- FORGE must add Key B — tests alone cannot prove correct security semantics
