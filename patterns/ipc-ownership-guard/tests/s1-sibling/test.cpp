#include <cstdint>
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
  class Stub {
    virtual int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) {
      uint64_t id = 0;
      data.ReadUint64(id);            // seed source
      Rosen::ClearUifirstCache(id);  // seed sink
      return 0;
    }
  };
  // one-ref alias
  class StubAlias {
    virtual int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) {
      uint64_t id = 0;
      MessageParcel& a = data;
      a.ReadInt32(*(int32_t*)&id);   // one-layer ref alias -> keep
      return 0;
    }
  };
  // known non-input (reply)
  class StubReply {
    virtual int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) {
      int32_t v = 0;
      reply.ReadInt32(v);            // known_non_input -> drop
      return 0;
    }
  };
  // write-direction (same shape, not read family)
  class StubWrite {
    virtual int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply) {
      int32_t v = 0;
      data.WriteInt32(v);            // SOURCE_TARGET_NOT_READ_FAMILY -> drop
      return 0;
    }
  };
};
