// Safe contrast: ClearUifirstCache(NodeId) WITH IsValidCallingPid guard
void SafeHandler(MessageParcel& data) {
    uint64_t nodeId = data.ReadUint64();
    if (IsValidCallingPid(nodeId)) {
        ClearUifirstCache(nodeId);
    }
}
