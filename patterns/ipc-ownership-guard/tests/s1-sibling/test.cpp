// Fixture for the S1 sibling-discovery pipeline. Self-contained (no system
// headers) so both the g++ e2e DB and the EDG test-extractor DB compile it;
// uint64_t/int32_t are typedef'd per the q2-flow/q3-guard fixture convention.
typedef unsigned long long uint64_t;
typedef unsigned int uint32_t;
typedef int int32_t;

namespace OHOS {
  class MessageParcel {
  public:
    void ReadUint64(uint64_t& v) {}
    void ReadInt32(int32_t& v) {}
    void ReadRaw(void* p, int len) {}
    void WriteInt32(int32_t& v) {}
  };
  namespace Rosen {
    void ClearUifirstCache(uint64_t id) {}
  };
  // Base interface so each stub's OnRemoteRequest is a genuine override
  // (MemberFunction.isOverride() in CodeQL). Without a base, every source
  // dropped to SOURCE_NOT_IPC_ENTRY (Task 20 e2e surfacing this defect).
  class IRemoteBroker {
  public:
    virtual int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) { return 0; }
  };
  class Stub : public IRemoteBroker {
    int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) override {
      uint64_t id = 0;
      data.ReadUint64(id);            // seed source
      Rosen::ClearUifirstCache(id);  // seed sink
      return 0;
    }
  };
  // one-ref alias
  class StubAlias : public IRemoteBroker {
    int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) override {
      uint64_t id = 0;
      MessageParcel& a = data;
      a.ReadInt32(*(int32_t*)&id);   // one-layer ref alias -> keep
      return 0;
    }
  };
  // known non-input (reply)
  class StubReply : public IRemoteBroker {
    int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) override {
      int32_t v = 0;
      reply.ReadInt32(v);            // known_non_input -> drop
      return 0;
    }
  };
  // write-direction (same shape, not read family)
  class StubWrite : public IRemoteBroker {
    int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) override {
      int32_t v = 0;
      data.WriteInt32(v);            // SOURCE_TARGET_NOT_READ_FAMILY -> drop
      return 0;
    }
  };
  // ReadRaw (pointer/return-value shape) -> q5f shape_miss: not a writable
  // first-lvalue-ref source candidate, so the independent name-family oracle
  // flags it shape_review_required.
  class StubReadRaw : public IRemoteBroker {
    int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) override {
      char buf[8];
      data.ReadRaw(buf, 8);          // shape_miss -> shape_review_required
      return 0;
    }
  };
};
