// Q3 guard test cases: blocking, wrong-variable, soft-flag, cross-case.
typedef unsigned long long uint64_t;
typedef int pid_t;

struct MessageParcel { bool ReadUint64(uint64_t& v) { return true; } };
void ReleaseDrawingImageCache(uint64_t id);
pid_t GetCallingPid();
pid_t ExtractPid(uint64_t id);
bool IsValidCallingPid(pid_t pid, pid_t callingPid);

// TEST 1: effective blocking guard — checks same var, breaks on failure.
// EXPECTED: NO MATCH (guard is effective)
void test1_blocking_guard(MessageParcel& data) {
    uint64_t uniqueId = 0;
    data.ReadUint64(uniqueId);
    if (ExtractPid(uniqueId) != GetCallingPid()) { return; }
    ReleaseDrawingImageCache(uniqueId);
}

// TEST 2: wrong-variable guard — checks different var.
// EXPECTED: MATCH (guard is ineffective)
void test2_wrong_variable(MessageParcel& data) {
    uint64_t uniqueId = 0;
    uint64_t otherId = 42;
    data.ReadUint64(uniqueId);
    if (ExtractPid(otherId) != GetCallingPid()) { return; }
    ReleaseDrawingImageCache(uniqueId);
}

// TEST 3: soft-flag guard — sets flag but doesn't block.
// EXPECTED: MATCH (guard is non-blocking)
void test3_soft_flag(MessageParcel& data) {
    uint64_t uniqueId = 0;
    data.ReadUint64(uniqueId);
    bool selfCapture = (ExtractPid(uniqueId) == GetCallingPid());
    ReleaseDrawingImageCache(uniqueId);
}

// TEST 4: guard in different case — not applicable to this source.
// EXPECTED: MATCH (guard doesn't protect this sink)
void test4_guard_in_different_case(MessageParcel& data, int code) {
    uint64_t uniqueId = 0;
    switch (code) {
        case 1: {
            data.ReadUint64(uniqueId);
            ReleaseDrawingImageCache(uniqueId);
            break;
        }
        case 2: {
            uint64_t otherId = 0;
            data.ReadUint64(otherId);
            if (ExtractPid(otherId) != GetCallingPid()) { return; }
            ReleaseDrawingImageCache(otherId);
            break;
        }
    }
}
