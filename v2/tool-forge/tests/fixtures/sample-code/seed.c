// Known seed: ClearUifirstCache(NodeId) without ExtractPid guard
void OnRemoteRequest(MessageParcel& data) {
    uint64_t nodeId = data.ReadUint64();
    ClearUifirstCache(nodeId);
}
