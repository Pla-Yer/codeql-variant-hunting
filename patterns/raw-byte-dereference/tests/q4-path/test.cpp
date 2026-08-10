// Q4 path query test: valid path query with no PathGraph warning.
typedef unsigned long long uint64_t;
typedef int pid_t;

struct MessageParcel { bool ReadUint64(uint64_t& v) { return true; } };
void ReleaseDrawingImageCache(uint64_t id);

void test_path(MessageParcel& data) {
    uint64_t uniqueId = 0;
    data.ReadUint64(uniqueId);
    ReleaseDrawingImageCache(uniqueId);
}
