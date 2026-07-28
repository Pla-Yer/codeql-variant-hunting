// Q2 flow test cases: direct, field, cast, multi-hop, unrelated.
typedef unsigned long long uint64_t;
typedef int pid_t;

struct MessageParcel { bool ReadUint64(uint64_t& v) { v = 42; return true; } };
void ReleaseDrawingImageCache(uint64_t id);
void ClearUifirstCache(uint64_t id);
pid_t GetCallingPid();

struct Target { uint64_t id; };

// TEST 1: direct flow — ReadUint64 writes to var, var used in sink.
// EXPECTED: MATCH (localFlow)
void test1_direct_flow(MessageParcel& data) {
    uint64_t uniqueId = 0;
    data.ReadUint64(uniqueId);
    ReleaseDrawingImageCache(uniqueId);
}

// TEST 2: field access — ReadUint64 writes to struct field.
// EXPECTED: MATCH (localFlow should trace through field)
void test2_field_flow(MessageParcel& data) {
    Target target;
    data.ReadUint64(target.id);
    ReleaseDrawingImageCache(target.id);
}

// TEST 3: cast wrapping — value wrapped in static_cast.
// EXPECTED: MATCH (localFlow should trace through cast)
void test3_cast_flow(MessageParcel& data) {
    uint64_t pid = 0;
    data.ReadUint64(pid);
    ClearUifirstCache(static_cast<uint64_t>(pid));
}

// TEST 4: multi-hop — ReadUint64 → var1 → var2 → sink.
// EXPECTED: MATCH (localFlow should trace multi-hop)
void test4_multihop_flow(MessageParcel& data) {
    uint64_t var1 = 0;
    data.ReadUint64(var1);
    uint64_t var2 = var1;
    ReleaseDrawingImageCache(var2);
}

// TEST 5: unrelated — ReadUint64 and sink in same function but not connected.
// EXPECTED: NO MATCH
void test5_unrelated(MessageParcel& data) {
    uint64_t uniqueId = 0;
    uint64_t otherId = 42;
    data.ReadUint64(uniqueId);
    ReleaseDrawingImageCache(otherId);
}
