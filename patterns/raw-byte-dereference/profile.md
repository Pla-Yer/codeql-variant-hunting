# Pattern: raw-byte-dereference

## Seed abstraction

A raw-byte read (from IPC Parcel, network buffer, or file) flows to a
`*reinterpret_cast<T*>(...)` dereference where the destination type `T`
and the buffer representation may be incompatible.

## Source family

- `Parcel::ReadUnpadBuffer` — reads raw bytes into a caller-provided buffer
- `MessageParcel::ReadUint64` / `ReadUint32` — reads typed values by reference
- Any function returning a pointer to untrusted data

## Sink family

- `*reinterpret_cast<T*>(rawBytes)` — the cast IS the deref's operand
  (AST-preserving extraction) or the deref's operand is the cast's inner
  operand (real compiled builds where the cast is elided)

## Guard family

- `size() >= sizeof(T)` — buffer length check before dereference
- `availableSize >= offset + sizeof(T)` — bounds check with offset
- Type tag validation before deserialization

## Required invariants

- Destination type and buffer representation are compatible
- The read buffer covers the dereferenced object
- No integer overflow in derived size/offset calculations

## Variant dimensions

- Renamed read wrappers (project-specific buffer readers)
- Declaration initializers and multi-hop local propagation
- Sibling generic deserializers and concrete type instantiations
- Build-mode fragility: `PointerDereferenceExpr.getOperand() = cast` holds
  on build-mode=none but may fail on real compiled builds
