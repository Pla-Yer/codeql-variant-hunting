// Fixture for the S1 sibling-discovery pipeline. Self-contained (no system
// headers) so both the g++ e2e DB and the EDG test-extractor DB compile it;
// uint64_t/int32_t are typedef'd per the q2-flow/q3-guard fixture convention.
typedef unsigned long long uint64_t;
typedef unsigned int uint32_t;
typedef int int32_t; typedef long long int64_t;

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
  // ---- Defect A guard cases (appended; preserves SEED_LINE=29 / KEEP_READINT32_LINE=39
  // and the fixture keep_count/q1 set of 3). ----
  // reply.ReadUint64: Read-family + IPC entry, but receiver is `reply` ->
  // drop SOURCE_RECEIVER_KNOWN_NON_INPUT (receiver precision preserved across
  // the broadened isParcelReadFamilyTarget).
  class StubReplyReadUint64 : public IRemoteBroker {
    int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) override {
      uint64_t v = 0;
      reply.ReadUint64(v);          // known_non_input -> drop
      return 0;
    }
  };
  // other::Parcel (wrong namespace, same class name): isConfiguredParcelReadDeclaringType
  // rejects it (hasQualifiedName("OHOS","Parcel") is namespace-qualified) ->
  // drop SOURCE_TARGET_NOT_READ_FAMILY.
  namespace other { class Parcel { public: void ReadUint64(uint64_t& v) {} }; };
  class StubOtherParcel : public IRemoteBroker {
    int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) override {
      uint64_t v = 0;
      other::Parcel p;
      p.ReadUint64(v);              // wrong namespace -> drop SOURCE_TARGET_NOT_READ_FAMILY
      return 0;
    }
  };
  // ---- Defect B sink cases (sink shape: uint64 key, no callingPid). ----
  // NodeId = uint64_t is a 2-step chain (NodeId -> uint64_t -> unsigned long long);
  // getUnspecifiedType fully resolves to unsigned long long (IntegralType, unsigned,
  // size 8) -> semantic hit. A single getUnderlyingType would stop at the uint64_t
  // typedef layer; getUnspecifiedType rides the full chain.
  namespace RosenNodeId64 {
    using NodeId = uint64_t;
    void ClearUifirstCache(NodeId id) {}  // hit: semantic (or configured-alias:NodeId)
  };
  // NodeId = uint32_t (size 4): the alias layer's size=8 guard rejects it ->
  // NOT a sink candidate.
  namespace RosenNodeId32 {
    using NodeId = uint32_t;
    void ClearUifirstCache(NodeId id) {}  // miss: alias size=8 guard
  };
  // Signed / wrong-size / callingPid overloads -> NOT sink candidates (verified
  // by absence from sink inventory).
  namespace RosenSinkMisc {
    void ClearUifirstCache(int64_t id) {}                  // miss: signed
    void ClearUifirstCache(uint32_t id) {}                 // miss: size 4
    void ClearUifirstCache(uint64_t id, int callingPid) {} // miss: callingPid (2nd param)
  };
  // All B sink cases live in a stub with NO kept source so the s1b decision is
  // SINK_NO_SOURCE_COOCCURRENCE (drop) -- keeps the fixture keep_count/q1 set at 3.
  class StubSinkCases : public IRemoteBroker {
    int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) override {
      uint64_t a = 0;
      RosenNodeId64::ClearUifirstCache(a);   // sink hit (NodeId)
      int64_t b = 0;
      RosenSinkMisc::ClearUifirstCache(b);   // not a sink candidate (signed)
      uint32_t c = 0;
      RosenSinkMisc::ClearUifirstCache(c);   // not a sink candidate (size 4)
      RosenSinkMisc::ClearUifirstCache(a, 0); // not a sink candidate (callingPid)
      RosenNodeId32::NodeId d = 0;
      RosenNodeId32::ClearUifirstCache(d);   // not a sink candidate (alias size guard)
      return 0;
    }
  };
};
