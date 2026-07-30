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
};
