# OpenHarmony graphic_2d profile

## Trust boundary

Treat data reconstructed from Parcel/MessageParcel, IPC stubs, command-list deserialization, and unmarshal helpers as crossing a trust boundary. This raises review priority but does not by itself prove attacker reachability.

Potential source families:

- `MessageParcel::Read*` and `Parcel::Read*`
- `Unmarshalling`, `Deserialize`, and `ReadFromParcel`
- DrawCmdList or recording command reconstruction
- project-specific buffer/data readers

Potential sink families:

- container `operator[]` and unchecked iterators
- pointer arithmetic and dereference
- `memcpy`, `memmove`, and similar byte-count APIs
- allocation, `resize`, and `reserve` lengths
- loop bounds and derived element counts
- Skia or adapter APIs that consume pointer/count pairs

## NinePatch seed abstraction

Known mechanism:

```text
x count or x-divisions size ----+
                                +-> derived cell count -> rect-types access
y count or y-divisions size ----+

required: x count agrees with x divisions
required: y count agrees with y divisions
required: rectTypes.size() covers the derived cell count
required: derived arithmetic does not overflow
```

The key defect class is a missing joint invariant across related fields or containers. Independent validation of each field is insufficient.

## Prioritized query families

1. Different container controls indexed access.
2. Product of two sizes/counts controls a third container.
3. Pointer originates from one object while count originates from another.
4. Count and container are independently deserialized without equality or coverage validation.
5. Sibling containers are consumed together without a joint length invariant.

## Suggested staged search

- Q0: exact NinePatch/rect-types seed.
- Q1: same-function `A`-controlled access of `B[i]`.
- Q2: derived product/sum controls `C[i]`, pointer/count API, or copy length.
- Q3: recognize only effective `C.size() >= derivedCount`-style guards and fail-closed equivalents.
- Q4: connect related fields to Parcel/DrawCmdList reconstruction.
- Q5: enumerate sibling commands with parallel arrays, count fields, grids, patches, vertices, colors, glyphs, or offsets.

## Database-mode boundary

For a `build-mode=none` database, emphasize local AST and short data-flow searches. Mark all results `database_mode: none` and `confidence: exploratory`. Do not infer absence across missing generated code, conditional compilation, or unextracted call chains.

## G2D-Sec handoff

Convert each new location to a RawIssue only after separating it from the original seed. Preserve:

- seed ID and query revision;
- controller and derived expression;
- accessed container or sink argument;
- missing joint invariant;
- local flow and guard evidence;
- trust-boundary hypothesis;
- extraction limitations.

Then pass it through intake, triage, challenge, and runtime validation. CodeQL discovery alone must not promote it to confirmed.
