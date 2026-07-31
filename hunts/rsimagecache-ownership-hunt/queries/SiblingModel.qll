import cpp
import SiblingIdentity

predicate matchesCandidate_0013186bcff3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3498 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3498 and
  fc.getLocation().getEndColumn() = 33 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_00304ed58fdb(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1138 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1138 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_0076e5144ed5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 884 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 884 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_00de77fa6722(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1069 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1069 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_0194a1272fb3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_surface_occlusion_change_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 36 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 36 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadFloat" and
  orderedParameterTypes(fc.getTarget()) = "float &"
}

predicate matchesCandidate_01ae50eae8d7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2303 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2303 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_020313e4674e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 92 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 92 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_024639b49991(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2280 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 2280 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_034cf0ff5a9c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_connect_to_render_process_stub.cpp" and
  fc.getLocation().getStartLine() = 86 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 86 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_0526319eabc7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/surface_capture_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 33 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 33 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_05285f178fe4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 901 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 901 and
  fc.getLocation().getEndColumn() = 61 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::TakeSurfaceCaptureSoloNode" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdconst RSSurfaceCaptureConfig &RSSurfaceCapturePermissions"
}

predicate matchesCandidate_0531a4389956(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1832 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 1832 and
  fc.getLocation().getEndColumn() = 48 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::UnRegisterSurfaceTransactionListener" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_053c96ab6292(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 743 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 743 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_061c72724d04(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 758 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 758 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_0654f458a711(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2330 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2330 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_0659c99e248f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1997 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1997 and
  fc.getLocation().getEndColumn() = 47 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenHDRFormat" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdScreenHDRFormat &"
}

predicate matchesCandidate_069e169556b3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 683 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 683 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_06a0eb78daf8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1347 and
  fc.getLocation().getStartColumn() = 65 and
  fc.getLocation().getEndLine() = 1347 and
  fc.getLocation().getEndColumn() = 65 and
  fc.getTarget().getQualifiedName() = "std::vector<RSScreenModeInfo, allocator<RSScreenModeInfo>>::operator[]" and
  orderedParameterTypes(fc.getTarget()) = "size_type"
}

predicate matchesCandidate_071d07753e20(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1729 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1729 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_07223bf92cbe(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2239 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2239 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_073a9136b3f7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1020 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1020 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_0767d2205a06(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 762 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 762 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_07c6c4e24d04(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 396 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 396 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_0835e291e0ba(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1116 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1116 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_08d0031422aa(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 155 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 155 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_0a6a78ef0e21(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2656 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2656 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_0aa8abf4a07b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 959 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 959 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_0b2a9d7ef1ab(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 969 and
  fc.getLocation().getStartColumn() = 73 and
  fc.getLocation().getEndLine() = 969 and
  fc.getLocation().getEndColumn() = 82 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_0b425d1a46fc(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2984 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2984 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_0c27728f18ee(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3119 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3119 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_0cc40ea5de45(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1080 and
  fc.getLocation().getStartColumn() = 19 and
  fc.getLocation().getEndLine() = 1080 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::FreezeScreen" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdboolbool"
}

predicate matchesCandidate_0ce04455d17d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1566 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1566 and
  fc.getLocation().getEndColumn() = 48 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenColorGamut" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdScreenColorGamut &"
}

predicate matchesCandidate_0cfaac296842(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 629 and
  fc.getLocation().getStartColumn() = 57 and
  fc.getLocation().getEndLine() = 629 and
  fc.getLocation().getEndColumn() = 66 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_0e2093592d13(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 781 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 781 and
  fc.getLocation().getEndColumn() = 26 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_0ee1dd8d7a34(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 488 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 488 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_0f14af56baa6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 861 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 861 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_1117cb4b4fb3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1235 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1235 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_116c840033d6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 885 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 885 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_11b1d1f0fe7e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 884 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 884 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_11f6ba3256e1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1773 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1773 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_1287e4488cf3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1865 and
  fc.getLocation().getStartColumn() = 18 and
  fc.getLocation().getEndLine() = 1865 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::SetDelegateMode" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdboolpid_t"
}

predicate matchesCandidate_135b6cc3f507(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 796 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 796 and
  fc.getLocation().getEndColumn() = 37 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::SetHidePrivacyContent" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdbooluint32_t &"
}

predicate matchesCandidate_135bee680ae6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1099 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 1099 and
  fc.getLocation().getEndColumn() = 28 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::SetHwcNodeBounds" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdfloatfloatfloatfloat"
}

predicate matchesCandidate_142eb05e2943(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1124 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1124 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_14380a54d58d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1380 and
  fc.getLocation().getStartColumn() = 24 and
  fc.getLocation().getEndLine() = 1380 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_147a36cb8694(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 495 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 495 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_157030d0f78c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1641 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1641 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_159c6159cc1b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 814 and
  fc.getLocation().getStartColumn() = 79 and
  fc.getLocation().getEndLine() = 814 and
  fc.getLocation().getEndColumn() = 88 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_161b0a702322(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1934 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1934 and
  fc.getLocation().getEndColumn() = 43 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetPixelFormat" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIderror"
}

predicate matchesCandidate_162482ecad8d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1425 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1425 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_168f4df704ed(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1163 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1163 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_1770dc22d0ab(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/composer/vsync/src/vsync_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 143 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 143 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_17eeb281e587(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 969 and
  fc.getLocation().getStartColumn() = 48 and
  fc.getLocation().getEndLine() = 969 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_17fd60d7bb07(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2996 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2996 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_180c8835683a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3062 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3062 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_182e054ce792(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1218 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1218 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_18431986fca5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 720 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 720 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_18b6e934cc47(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1819 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1819 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_18bcb3a26aec(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3095 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3095 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_19b15b86a3ea(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_render_service_stub.cpp" and
  fc.getLocation().getStartLine() = 68 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 68 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_19fecbc3c27f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1708 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1708 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadFloat" and
  orderedParameterTypes(fc.getTarget()) = "float &"
}

predicate matchesCandidate_19fff280fa41(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/screen_supported_hdr_formats_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 37 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 37 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_1a5ccbac27a0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 810 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 810 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_1addcfde2aa8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1481 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 1481 and
  fc.getLocation().getEndColumn() = 35 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenVCPFeature" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIduint8_tuint16_t &uint16_t &int32_t &"
}

predicate matchesCandidate_1b289d1f6ccc(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2015 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2015 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_1b52b8c6d6dc(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1171 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1171 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_1be55d705aca(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2741 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2741 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_1c1452e0ee82(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1430 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1430 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_1c6098559c57(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2477 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 2477 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_1cd324c8cbc8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 586 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 586 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_1d07423a5dee(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1236 and
  fc.getLocation().getStartColumn() = 76 and
  fc.getLocation().getEndLine() = 1236 and
  fc.getLocation().getEndColumn() = 85 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_1e56b266f491(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 274 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 274 and
  fc.getLocation().getEndColumn() = 44 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIServiceToRenderConnection::AvcodecVideoGet" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_1e6e7a8fce23(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1860 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1860 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_1faef3294a96(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1664 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1664 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetVirtualScreenAutoRotation" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdbool"
}

predicate matchesCandidate_202b3fecec2e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1870 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 1870 and
  fc.getLocation().getEndColumn() = 33 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenFrameGravity" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdint32_t"
}

predicate matchesCandidate_203cfae53f79(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1080 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 1080 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIServiceToRenderConnection::NotifyScreenRefresh" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_2056cc6c5d44(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2505 and
  fc.getLocation().getStartColumn() = 52 and
  fc.getLocation().getEndLine() = 2505 and
  fc.getLocation().getEndColumn() = 61 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_20d4da449b82(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 695 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 695 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_21bff992e0ae(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 610 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 610 and
  fc.getLocation().getEndColumn() = 41 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetVirtualScreenTypeBlackList" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdvector<unsigned char, allocator<unsigned char>> &int32_t &"
}

predicate matchesCandidate_21f735bd8bac(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1439 and
  fc.getLocation().getStartColumn() = 39 and
  fc.getLocation().getEndLine() = 1439 and
  fc.getLocation().getEndColumn() = 51 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenData" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_2222993dcd51(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1155 and
  fc.getLocation().getStartColumn() = 52 and
  fc.getLocation().getEndLine() = 1155 and
  fc.getLocation().getEndColumn() = 61 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_227655739a60(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1814 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1814 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_22967851474f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1339 and
  fc.getLocation().getStartColumn() = 66 and
  fc.getLocation().getEndLine() = 1339 and
  fc.getLocation().getEndColumn() = 88 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenSupportedModes" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_22ae96f23f22(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1713 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1713 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_22e1065d3b6e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2386 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 2386 and
  fc.getLocation().getEndColumn() = 48 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::ResizeVirtualScreen" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIduint32_tuint32_t"
}

predicate matchesCandidate_232883dc12fa(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 921 and
  fc.getLocation().getStartColumn() = 31 and
  fc.getLocation().getEndLine() = 921 and
  fc.getLocation().getEndColumn() = 49 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenActiveMode" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIduint32_t"
}

predicate matchesCandidate_236a10d3f221(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2191 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 2191 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::UnRegisterTypeface" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_23ce5ae74d34(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 542 and
  fc.getLocation().getStartColumn() = 49 and
  fc.getLocation().getEndLine() = 542 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_2426f6f40d2b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/surface_capture_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 46 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 46 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_2464d6dad3b9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2099 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2099 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_24ff8d212219(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1334 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1334 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_264e615e7202(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1647 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 1647 and
  fc.getLocation().getEndColumn() = 62 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetVirtualMirrorScreenCanvasRotation" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdbool"
}

predicate matchesCandidate_26f01291bb39(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 514 and
  fc.getLocation().getStartColumn() = 28 and
  fc.getLocation().getEndLine() = 514 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "std::vector<SurfaceRegionConfig, allocator<SurfaceRegionConfig>>::reserve" and
  orderedParameterTypes(fc.getTarget()) = "size_type"
}

predicate matchesCandidate_26f0aeac8b4d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2543 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2543 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_2717c0b7309a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 932 and
  fc.getLocation().getStartColumn() = 75 and
  fc.getLocation().getEndLine() = 932 and
  fc.getLocation().getEndColumn() = 83 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_27dcc84beeac(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 419 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 419 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_2827e967edec(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 462 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 462 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_28739086c942(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1828 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1828 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_28cbc0a668be(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3499 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3499 and
  fc.getLocation().getEndColumn() = 33 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_29584b6178c1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 804 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 804 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_2993ce07f128(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 885 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 885 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_29cc0cf0325c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2317 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2317 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_2a1c5695f270(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/brightness_info_change_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 35 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 35 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_2adfbd42f429(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 659 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 659 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_2b21b6172675(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1628 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1628 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_2b73720bf760(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3204 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3204 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_2c97cd1609c6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1793 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1793 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_2d1327dc608f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1247 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1247 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_2d249f0732d6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 749 and
  fc.getLocation().getStartColumn() = 45 and
  fc.getLocation().getEndLine() = 749 and
  fc.getLocation().getEndColumn() = 53 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_2d25153b947c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 503 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 503 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_2d666d8bcf2d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1640 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1640 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadFloat" and
  orderedParameterTypes(fc.getTarget()) = "float &"
}

predicate matchesCandidate_2dac1e28d7e4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 487 and
  fc.getLocation().getStartColumn() = 24 and
  fc.getLocation().getEndLine() = 487 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_2dcf06b3ad2f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 814 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 814 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_2dfd199f3af6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 524 and
  fc.getLocation().getStartColumn() = 68 and
  fc.getLocation().getEndLine() = 524 and
  fc.getLocation().getEndColumn() = 76 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_2f8a307de2d4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 255 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 255 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_2fe8be4f46d6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 146 and
  fc.getLocation().getStartColumn() = 33 and
  fc.getLocation().getEndLine() = 146 and
  fc.getLocation().getEndColumn() = 71 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIServiceToRenderConnection::NotifyScreenPropertyChangedInfoToRender" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdScreenPropertyTypeconst sptr<ScreenPropertyBase> &"
}

predicate matchesCandidate_306b80b1a9f7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2542 and
  fc.getLocation().getStartColumn() = 85 and
  fc.getLocation().getEndLine() = 2542 and
  fc.getLocation().getEndColumn() = 94 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_3084942673d0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_connect_to_render_process_stub.cpp" and
  fc.getLocation().getStartLine() = 59 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 59 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_3138da31742b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/screen_change_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 42 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 42 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_31411e8e78ac(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 969 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 969 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_319a2278047e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 80 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 80 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_31f3450d527c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3475 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3475 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_322698f977a5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2105 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 2105 and
  fc.getLocation().getEndColumn() = 42 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenType" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdRSScreenType &"
}

predicate matchesCandidate_3229767a078c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1411 and
  fc.getLocation().getStartColumn() = 51 and
  fc.getLocation().getEndLine() = 1411 and
  fc.getLocation().getEndColumn() = 69 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenCapability" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_32851cc1afe0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1052 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1052 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_32c9688b5bd0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 685 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 685 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_3343500e4b22(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1675 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1675 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_334ec9c1647f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1256 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 1256 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenPowerStatus" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdScreenPowerStatus"
}

predicate matchesCandidate_33b642da1431(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1675 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1675 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_33d016621a0d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2828 and
  fc.getLocation().getStartColumn() = 50 and
  fc.getLocation().getEndLine() = 2828 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_34997a34da26(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 703 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 703 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_349d785ed7b0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 604 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 604 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_34abea79631f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1763 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1763 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_34e7d807e131(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1096 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1096 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_34f52d29b3a4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2281 and
  fc.getLocation().getStartColumn() = 45 and
  fc.getLocation().getEndLine() = 2281 and
  fc.getLocation().getEndColumn() = 53 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_351b8cd26e54(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2381 and
  fc.getLocation().getStartColumn() = 74 and
  fc.getLocation().getEndLine() = 2381 and
  fc.getLocation().getEndColumn() = 83 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_35aff470cb60(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 750 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 750 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_37150959a28b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 621 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 621 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_38ade75db23d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1283 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1283 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_39e04ed2889b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2153 and
  fc.getLocation().getStartColumn() = 57 and
  fc.getLocation().getEndLine() = 2153 and
  fc.getLocation().getEndColumn() = 66 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_3abc349867d5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1448 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1448 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_3beaca8e9efa(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3497 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3497 and
  fc.getLocation().getEndColumn() = 33 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_3c4c3e7d860a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 504 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 504 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_3d0a91b6504a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1498 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 1498 and
  fc.getLocation().getEndColumn() = 35 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenVCPFeature" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIduint8_tuint16_t"
}

predicate matchesCandidate_3d79c89d3c69(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1288 and
  fc.getLocation().getStartColumn() = 31 and
  fc.getLocation().getEndLine() = 1288 and
  fc.getLocation().getEndColumn() = 45 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetAsMainScreen" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdbool"
}

predicate matchesCandidate_3d99937ea796(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 679 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 679 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_3e9b31b22f30(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1104 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1104 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_3f05ecd2a3eb(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 971 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 971 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_3f6967e87bd4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1236 and
  fc.getLocation().getStartColumn() = 51 and
  fc.getLocation().getEndLine() = 1236 and
  fc.getLocation().getEndColumn() = 58 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_3fb467b9a303(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 879 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 879 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::TakeSurfaceCapture" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdsptr<RSISurfaceCaptureCallback>const RSSurfaceCaptureConfig &const RSSurfaceCaptureBlurParam &const Rect &RSSurfaceCapturePermissions"
}

predicate matchesCandidate_3fb4a91e21ec(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1093 and
  fc.getLocation().getStartColumn() = 53 and
  fc.getLocation().getEndLine() = 1093 and
  fc.getLocation().getEndColumn() = 61 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadFloat" and
  orderedParameterTypes(fc.getTarget()) = "float &"
}

predicate matchesCandidate_4068feb0b58a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 831 and
  fc.getLocation().getStartColumn() = 33 and
  fc.getLocation().getEndLine() = 831 and
  fc.getLocation().getEndColumn() = 54 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIServiceToRenderConnection::SetRogScreenResolution" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIduint32_tuint32_t"
}

predicate matchesCandidate_4080e5ffac6e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1368 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1368 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_40bcfaa02003(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3040 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3040 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_40f94a13862a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 481 and
  fc.getLocation().getStartColumn() = 63 and
  fc.getLocation().getEndLine() = 481 and
  fc.getLocation().getEndColumn() = 71 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_415ea99aff69(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3165 and
  fc.getLocation().getStartColumn() = 52 and
  fc.getLocation().getEndLine() = 3165 and
  fc.getLocation().getEndColumn() = 61 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_426d74e29d12(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1819 and
  fc.getLocation().getStartColumn() = 45 and
  fc.getLocation().getEndLine() = 1819 and
  fc.getLocation().getEndColumn() = 53 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_4287968f551c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1454 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 1454 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenBacklight" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tint32_t &"
}

predicate matchesCandidate_42b7f4476e0e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1320 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1320 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_431a34e00fa7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1003 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 1003 and
  fc.getLocation().getEndColumn() = 62 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenCurrentRefreshRate" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_4366a9797c4d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 916 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 916 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_440b3ca61049(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1549 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1549 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_4424bccace00(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1139 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1139 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_443e507918bb(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1187 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1187 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_4621f5d4da67(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1905 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1905 and
  fc.getLocation().getEndColumn() = 43 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetPixelFormat" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId<error-type> &"
}

predicate matchesCandidate_4673ebfee7d8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 741 and
  fc.getLocation().getStartColumn() = 89 and
  fc.getLocation().getEndLine() = 741 and
  fc.getLocation().getEndColumn() = 97 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_46acc46c7f38(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 970 and
  fc.getLocation().getStartColumn() = 49 and
  fc.getLocation().getEndLine() = 970 and
  fc.getLocation().getEndColumn() = 58 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_486c3d9e3e4d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2055 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2055 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_48f5bef1bcbd(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1408 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1408 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_48fa55537307(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1600 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1600 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_48fd2c4d734d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 671 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 671 and
  fc.getLocation().getEndColumn() = 25 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::GetBitmap" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdBitmap &bool &"
}

predicate matchesCandidate_493575817ed6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 238 and
  fc.getLocation().getStartColumn() = 48 and
  fc.getLocation().getEndLine() = 238 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_496744f5d147(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 911 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 911 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_496f37cacf39(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 899 and
  fc.getLocation().getStartColumn() = 39 and
  fc.getLocation().getEndLine() = 899 and
  fc.getLocation().getEndColumn() = 48 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_49741afa9ef7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3030 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 3030 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::RegisterUIExtensionCallback" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tsptr<RSIUIExtensionCallback>bool"
}

predicate matchesCandidate_49ac46fd68ac(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 442 and
  fc.getLocation().getStartColumn() = 24 and
  fc.getLocation().getEndLine() = 442 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_4a30b20595c9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 661 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 661 and
  fc.getLocation().getEndColumn() = 37 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::AddVirtualScreenWhiteList" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdconst vector<unsigned long, allocator<unsigned long>> &int32_t &"
}

predicate matchesCandidate_4a96fffa2b11(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 461 and
  fc.getLocation().getStartColumn() = 49 and
  fc.getLocation().getEndLine() = 461 and
  fc.getLocation().getEndColumn() = 58 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_4ab7021c57ae(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 965 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 965 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_4b0f2fdb6535(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 757 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 757 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_4b155afdc65b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 135 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 135 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_4b4e85d5da41(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2020 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 2020 and
  fc.getLocation().getEndColumn() = 47 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenHDRFormat" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdint32_t"
}

predicate matchesCandidate_4bb493e51f34(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1473 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1473 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_4c248e85f246(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_surface_buffer_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 61 and
  fc.getLocation().getStartColumn() = 39 and
  fc.getLocation().getEndLine() = 61 and
  fc.getLocation().getEndColumn() = 46 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_4c58ddf182b8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1257 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 1257 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::SetWindowContainer" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdbool"
}

predicate matchesCandidate_4cc5dbacefd9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3062 and
  fc.getLocation().getStartColumn() = 86 and
  fc.getLocation().getEndLine() = 3062 and
  fc.getLocation().getEndColumn() = 93 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_4d17acf3be18(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1145 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1145 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_4da1f1fb66c0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1171 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1171 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_4db9f15475c4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_uiextension_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 36 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 36 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_4dbc01e40957(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3403 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 3403 and
  fc.getLocation().getEndColumn() = 44 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::AvcodecVideoGet" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_4e3b61c6059e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2153 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 2153 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_4e744985d278(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2381 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2381 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_4e889ed6e463(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1630 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1630 and
  fc.getLocation().getEndColumn() = 48 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenCorrection" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdScreenRotation"
}

predicate matchesCandidate_4f07a9044546(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2036 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 2036 and
  fc.getLocation().getEndColumn() = 58 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenSupportedColorSpaces" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdvector<<error-type>, allocator<<error-type>>> &"
}

predicate matchesCandidate_4f9d2d130ece(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 740 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 740 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_5073873e6227(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2668 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2668 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_51cbc27401a6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1531 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 1531 and
  fc.getLocation().getEndColumn() = 45 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_5201f0ffdd92(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 932 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 932 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_526b03cfe547(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 605 and
  fc.getLocation().getStartColumn() = 33 and
  fc.getLocation().getEndLine() = 605 and
  fc.getLocation().getEndColumn() = 42 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_526ed9987710(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1110 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1110 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_52a465efa123(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/surface_capture_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 58 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 58 and
  fc.getLocation().getEndColumn() = 28 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSISurfaceCaptureCallback::OnSurfaceCapture" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdconst RSSurfaceCaptureConfig &PixelMap *CaptureErrorPixelMap *"
}

predicate matchesCandidate_53cf1e2ecde6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 161 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 161 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_53d4fb6830b9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 805 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 805 and
  fc.getLocation().getEndColumn() = 35 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetVirtualScreenSurface" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdsptr<Surface>"
}

predicate matchesCandidate_54aec4aa9936(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2493 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2493 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_552e90256803(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 472 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 472 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_554a89f34c50(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 976 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 976 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SyncFrameRateRange" and
  orderedParameterTypes(fc.getTarget()) = "FrameRateLinkerIdconst FrameRateRange &int32_t"
}

predicate matchesCandidate_55a2bc37af24(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1129 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1129 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_566ff7c252b2(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 982 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 982 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_56b7c773ce07(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3165 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 3165 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_57da0203593d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 487 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 487 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_580c580069d7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3084 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3084 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_58902c6f8938(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1659 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1659 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_58dfb6063740(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 502 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 502 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_59d3107a69a3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2125 and
  fc.getLocation().getStartColumn() = 53 and
  fc.getLocation().getEndLine() = 2125 and
  fc.getLocation().getEndColumn() = 62 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_59dca292cc18(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2189 and
  fc.getLocation().getStartColumn() = 35 and
  fc.getLocation().getEndLine() = 2189 and
  fc.getLocation().getEndColumn() = 44 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_5a34f47555b6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 552 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 552 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_5bc0cba9c5f5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 952 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 952 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_5bfab055c606(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1723 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1723 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_5c74647b05d7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/composer/vsync/src/vsync_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 69 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 69 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_5e4f5bc0d3ae(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 931 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 931 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIServiceToRenderConnection::GetRealtimeRefreshRate" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_5e59d51183d9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1252 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 1252 and
  fc.getLocation().getEndColumn() = 45 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_5f0c74fd6957(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1262 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1262 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_5f2c633d94ee(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1093 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1093 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadFloat" and
  orderedParameterTypes(fc.getTarget()) = "float &"
}

predicate matchesCandidate_604b0bb01afa(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 340 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 340 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_605630abcc79(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 916 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 916 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_60f26c4680d5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 525 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 525 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_6108396210f1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_frame_stability_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 35 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 35 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_614596eb4697(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1240 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 1240 and
  fc.getLocation().getEndColumn() = 40 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::DisablePowerOffRenderControl" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_61741606ad34(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 631 and
  fc.getLocation().getStartColumn() = 33 and
  fc.getLocation().getEndLine() = 631 and
  fc.getLocation().getEndColumn() = 42 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_61777d0015b9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2792 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2792 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_61cf099052a2(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/active_screen_id_changed_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 38 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 38 and
  fc.getLocation().getEndColumn() = 35 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIActiveScreenIdChangedCallback::OnActiveScreenIdChanged" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_6205d4249746(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/screen_change_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 35 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 35 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_63544ec4e079(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_surface_buffer_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 60 and
  fc.getLocation().getStartColumn() = 33 and
  fc.getLocation().getEndLine() = 60 and
  fc.getLocation().getEndColumn() = 42 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_638ecb475f62(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2606 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 2606 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_6476c4f50648(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_transaction_data_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 35 and
  fc.getLocation().getStartColumn() = 64 and
  fc.getLocation().getEndLine() = 35 and
  fc.getLocation().getEndColumn() = 73 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_64c61259a182(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2348 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2348 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_65217fa68ed5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 678 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 678 and
  fc.getLocation().getEndColumn() = 40 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::RemoveVirtualScreenWhiteList" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdconst vector<unsigned long, allocator<unsigned long>> &int32_t &"
}

predicate matchesCandidate_65318fb3ade2(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2542 and
  fc.getLocation().getStartColumn() = 54 and
  fc.getLocation().getEndLine() = 2542 and
  fc.getLocation().getEndColumn() = 61 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_65e602418244(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 501 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 501 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_65f5b07c2f80(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 581 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 581 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::RemoveVirtualScreenSurface" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdconst vector<sptr<Surface>, allocator<sptr<Surface>>> &"
}

predicate matchesCandidate_66e42c3f768d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2828 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2828 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_67d9dcbe6c2b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1539 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1539 and
  fc.getLocation().getEndColumn() = 59 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenSupportedMetaDataKeys" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdvector<ScreenHDRMetadataKey, allocator<ScreenHDRMetadataKey>> &"
}

predicate matchesCandidate_6a58c2bbae0a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2255 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2255 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_6a5f44d381d7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2280 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2280 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_6aa2e6347ec3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1097 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1097 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_6b35471b882a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1131 and
  fc.getLocation().getStartColumn() = 19 and
  fc.getLocation().getEndLine() = 1131 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::GetScreenHDRStatus" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdHdrStatus &int32_t &"
}

predicate matchesCandidate_6b5c97c041aa(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1875 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1875 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_6b658f866c04(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1326 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 1326 and
  fc.getLocation().getEndColumn() = 35 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenActiveMode" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tRSScreenModeInfo &"
}

predicate matchesCandidate_6bfbd4acc969(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 720 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 720 and
  fc.getLocation().getEndColumn() = 54 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_6c308e91a490(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2643 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2643 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_6c3e4e769ce7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1514 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1514 and
  fc.getLocation().getEndColumn() = 67 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::RegisterSurfaceOcclusionChangeCallback" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdsptr<RSISurfaceOcclusionChangeCallback>vector<float, allocator<float>> &"
}

predicate matchesCandidate_6cbb73e2216a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 638 and
  fc.getLocation().getStartColumn() = 21 and
  fc.getLocation().getEndLine() = 638 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIServiceToRenderConnection::RegisterTypeface" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tshared_ptr<Typeface> &"
}

predicate matchesCandidate_6d7a3e025b97(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3181 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3181 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_6dc2fc40416a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1819 and
  fc.getLocation().getStartColumn() = 67 and
  fc.getLocation().getEndLine() = 1819 and
  fc.getLocation().getEndColumn() = 75 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_6dddafcb14bb(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1690 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1690 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_6e189db7c8e3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 754 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 754 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_6efe2df3af6e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 878 and
  fc.getLocation().getStartColumn() = 40 and
  fc.getLocation().getEndLine() = 878 and
  fc.getLocation().getEndColumn() = 49 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_6f9e90150313(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2463 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2463 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_705e74778971(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1737 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1737 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_7069f02bc4c1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_frame_rate_linker_expected_fps_update_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 40 and
  fc.getLocation().getStartColumn() = 50 and
  fc.getLocation().getEndLine() = 40 and
  fc.getLocation().getEndColumn() = 59 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_70bda12e4b2c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1102 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 1102 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetRefreshInfoToSP" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdstring &"
}

predicate matchesCandidate_7115fab320c5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1473 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1473 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_71846db7444d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3367 and
  fc.getLocation().getStartColumn() = 48 and
  fc.getLocation().getEndLine() = 3367 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_719718ae3403(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/pointer_render/pointer_luminance_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 33 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 33 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_719b0b5b8507(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 292 and
  fc.getLocation().getStartColumn() = 24 and
  fc.getLocation().getEndLine() = 292 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_720b62e246e8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2078 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2078 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_730245b531c7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 663 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 663 and
  fc.getLocation().getEndColumn() = 45 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_7302bbce4a61(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 778 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 778 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_7419156631bd(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 697 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 697 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_747776c81923(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_first_frame_commit_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 40 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 40 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt64" and
  orderedParameterTypes(fc.getTarget()) = "int64_t &"
}

predicate matchesCandidate_74a336629bd3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 729 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 729 and
  fc.getLocation().getEndColumn() = 50 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenSecurityMask" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdshared_ptr<PixelMap>"
}

predicate matchesCandidate_74ac34955f0c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 783 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 783 and
  fc.getLocation().getEndColumn() = 41 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetCastScreenEnableSkipWindow" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdbool"
}

predicate matchesCandidate_74eec7ca3120(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1899 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1899 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_76004f4a20cc(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 297 and
  fc.getLocation().getStartColumn() = 59 and
  fc.getLocation().getEndLine() = 297 and
  fc.getLocation().getEndColumn() = 59 and
  fc.getTarget().getQualifiedName() = "std::vector<MemoryGraphic, allocator<MemoryGraphic>>::operator[]" and
  orderedParameterTypes(fc.getTarget()) = "size_type"
}

predicate matchesCandidate_76157e15fbf9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3107 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3107 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_76611dff5871(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1972 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1972 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenSupportedHDRFormats" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdvector<ScreenHDRFormat, allocator<ScreenHDRFormat>> &sptr<RSIScreenSupportedHdrFormatsCallback>"
}

predicate matchesCandidate_76a7e3ec50be(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1110 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1110 and
  fc.getLocation().getEndColumn() = 46 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::GetBrightnessInfo" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdBrightnessInfo &"
}

predicate matchesCandidate_76d39b5e6c90(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1585 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1585 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_770db2739812(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1860 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1860 and
  fc.getLocation().getEndColumn() = 54 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_781188c5b0de(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/screen_change_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 35 and
  fc.getLocation().getStartColumn() = 73 and
  fc.getLocation().getEndLine() = 35 and
  fc.getLocation().getEndColumn() = 81 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_781833c14e01(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 351 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 351 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_7848a480401f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1808 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1808 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_787dc8180ae0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2125 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2125 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_788e6bb14172(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 844 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 844 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_78a0ddd3c16a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1067 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 1067 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetRealtimeRefreshRate" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_78b7433dcb6d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2857 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2857 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_78cf002517e8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1659 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1659 and
  fc.getLocation().getEndColumn() = 54 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_79a0cc3bdb8c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 461 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 461 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_7a6aa31e775f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3462 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3462 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_7a859bfd5b13(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1153 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1153 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_7a96b7d1d4cd(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1719 and
  fc.getLocation().getStartColumn() = 31 and
  fc.getLocation().getEndLine() = 1719 and
  fc.getLocation().getEndColumn() = 49 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetPanelPowerStatus" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdPanelPowerStatus &"
}

predicate matchesCandidate_7aaf765ee00c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 644 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 644 and
  fc.getLocation().getEndColumn() = 40 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::RemoveVirtualScreenBlackList" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdconst vector<unsigned long, allocator<unsigned long>> &int32_t &"
}

predicate matchesCandidate_7af09344b9d8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 411 and
  fc.getLocation().getStartColumn() = 66 and
  fc.getLocation().getEndLine() = 411 and
  fc.getLocation().getEndColumn() = 76 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_7afc13f3bb10(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 627 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 627 and
  fc.getLocation().getEndColumn() = 37 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::AddVirtualScreenBlackList" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdconst vector<unsigned long, allocator<unsigned long>> &int32_t &"
}

predicate matchesCandidate_7bb927a80249(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 541 and
  fc.getLocation().getStartColumn() = 56 and
  fc.getLocation().getEndLine() = 541 and
  fc.getLocation().getEndColumn() = 64 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_7c078a9f9d21(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2570 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 2570 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_7c41f29be824(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 741 and
  fc.getLocation().getStartColumn() = 45 and
  fc.getLocation().getEndLine() = 741 and
  fc.getLocation().getEndColumn() = 53 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_7cf8a2f39bb3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2505 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2505 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_7d5edcaa1056(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1187 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1187 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_7d752d56dc24(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3096 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3096 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_7e63f9df9724(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 884 and
  fc.getLocation().getStartColumn() = 75 and
  fc.getLocation().getEndLine() = 884 and
  fc.getLocation().getEndColumn() = 83 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_7eed9c43305a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 789 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 789 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_7f3087ed5e31(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3204 and
  fc.getLocation().getStartColumn() = 75 and
  fc.getLocation().getEndLine() = 3204 and
  fc.getLocation().getEndColumn() = 83 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_7f650776b91d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 524 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 524 and
  fc.getLocation().getEndColumn() = 35 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_7f6e36cc5c66(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 576 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 576 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_801a34c8399f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 778 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 778 and
  fc.getLocation().getEndColumn() = 54 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_80534bd92197(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 741 and
  fc.getLocation().getStartColumn() = 67 and
  fc.getLocation().getEndLine() = 741 and
  fc.getLocation().getEndColumn() = 75 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_81245c01f5be(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 129 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 129 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_827d6cbe32e0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 941 and
  fc.getLocation().getStartColumn() = 50 and
  fc.getLocation().getEndLine() = 941 and
  fc.getLocation().getEndColumn() = 58 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_82fc25bca7ff(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 600 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 600 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_839da668f685(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1340 and
  fc.getLocation().getStartColumn() = 24 and
  fc.getLocation().getEndLine() = 1340 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_83d6ce5a2a91(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 307 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 307 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_83e637dc51c5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1622 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1622 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_844124ef1acf(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 940 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 940 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::TakeSelfSurfaceCapture" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdsptr<RSISurfaceCaptureCallback>const RSSurfaceCaptureConfig &"
}

predicate matchesCandidate_84549280437a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 937 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 937 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenRefreshRate" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdint32_tint32_t"
}

predicate matchesCandidate_847b153fb914(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1420 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1420 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_8664e82db021(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 447 and
  fc.getLocation().getStartColumn() = 28 and
  fc.getLocation().getEndLine() = 447 and
  fc.getLocation().getEndColumn() = 38 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_86cd4b762319(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1052 and
  fc.getLocation().getStartColumn() = 50 and
  fc.getLocation().getEndLine() = 1052 and
  fc.getLocation().getEndColumn() = 58 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_87f0f7473eb8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 750 and
  fc.getLocation().getStartColumn() = 45 and
  fc.getLocation().getEndLine() = 750 and
  fc.getLocation().getEndColumn() = 53 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_880619aa5fa9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2679 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2679 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_88b8226d1e82(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 119 and
  fc.getLocation().getStartColumn() = 33 and
  fc.getLocation().getEndLine() = 119 and
  fc.getLocation().getEndColumn() = 66 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIServiceToRenderConnection::NotifyScreenDisconnectInfoToRender" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_894e7801c6bc(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 942 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 942 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_8a2cfbbad619(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1493 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1493 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_8a73f343a98c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2804 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2804 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_8ac157df70f4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1025 and
  fc.getLocation().getStartColumn() = 42 and
  fc.getLocation().getEndLine() = 1025 and
  fc.getLocation().getEndColumn() = 71 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenSupportedRefreshRates" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_8ae0abe4b0ce(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3286 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3286 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_8b1d784259ac(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1635 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1635 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_8b79d9518491(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3325 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 3325 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_8c3c0a1b2049(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1284 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1284 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_8c5b2286ad14(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/brightness_info_change_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 46 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 46 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIBrightnessInfoChangeCallback::OnBrightnessInfoChange" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdconst BrightnessInfo &"
}

predicate matchesCandidate_8c9a69408dd9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 506 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 506 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_8d6e521058ec(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1219 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1219 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_8dc97abedbf4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1532 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1532 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_8df6dd16b4b7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1093 and
  fc.getLocation().getStartColumn() = 83 and
  fc.getLocation().getEndLine() = 1093 and
  fc.getLocation().getEndColumn() = 91 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadFloat" and
  orderedParameterTypes(fc.getTarget()) = "float &"
}

predicate matchesCandidate_8e0abb922d59(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/hgm_config_change_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 56 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 56 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_8e0dc037f9c1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1757 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1757 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_8f77ca75bfe0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 575 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 575 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_8fa3653ed148(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1026 and
  fc.getLocation().getStartColumn() = 24 and
  fc.getLocation().getEndLine() = 1026 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_9049e59926f8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3398 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3398 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_917daf314c92(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1493 and
  fc.getLocation().getStartColumn() = 75 and
  fc.getLocation().getEndLine() = 1493 and
  fc.getLocation().getEndColumn() = 84 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint16" and
  orderedParameterTypes(fc.getTarget()) = "uint16_t &"
}

predicate matchesCandidate_91eff1c9619b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1777 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1777 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_92bba19f38c6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1075 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1075 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_92d9aeb44493(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/composer/vsync/src/vsync_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 110 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 110 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_942b9ebbc2c8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 436 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 436 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_94c807a62c30(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_connect_to_render_process_stub.cpp" and
  fc.getLocation().getStartLine() = 77 and
  fc.getLocation().getStartColumn() = 24 and
  fc.getLocation().getEndLine() = 77 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_94ecfe9a9d94(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2521 and
  fc.getLocation().getStartColumn() = 52 and
  fc.getLocation().getEndLine() = 2521 and
  fc.getLocation().getEndColumn() = 61 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_950d82f3c98b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1585 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1585 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_9573fc4a66d5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2255 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 2255 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_95c993a7ce52(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2280 and
  fc.getLocation().getStartColumn() = 69 and
  fc.getLocation().getEndLine() = 2280 and
  fc.getLocation().getEndColumn() = 77 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_96af8b53a30b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1208 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1208 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetDisplayIdentificationData" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIduint8_t &vector<unsigned char, allocator<unsigned char>> &"
}

predicate matchesCandidate_972c4c9d7f96(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1943 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1943 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_9776874786a9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1247 and
  fc.getLocation().getStartColumn() = 51 and
  fc.getLocation().getEndLine() = 1247 and
  fc.getLocation().getEndColumn() = 58 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_97ed48c79481(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1094 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1094 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadFloat" and
  orderedParameterTypes(fc.getTarget()) = "float &"
}

predicate matchesCandidate_9823df5db8e2(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3072 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3072 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_98f474da8ce4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1026 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1026 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_99e191fe18a1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1192 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1192 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetVirtualScreenResolution" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIduint32_tuint32_t"
}

predicate matchesCandidate_99f9cb1b7521(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 576 and
  fc.getLocation().getStartColumn() = 54 and
  fc.getLocation().getEndLine() = 576 and
  fc.getLocation().getEndColumn() = 62 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_9a0dd2e3e6b1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 876 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 876 and
  fc.getLocation().getEndColumn() = 35 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_9a3fc40ab42b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 494 and
  fc.getLocation().getStartColumn() = 58 and
  fc.getLocation().getEndLine() = 494 and
  fc.getLocation().getEndColumn() = 67 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_9a64a7a4f1db(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 425 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 425 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadFloat" and
  orderedParameterTypes(fc.getTarget()) = "float &"
}

predicate matchesCandidate_9a7ebc21bee0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2690 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2690 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_9adbffea2c94(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 987 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 987 and
  fc.getLocation().getEndColumn() = 26 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_9b10e520afb0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1771 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1771 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_9c4fa65482cc(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 741 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 741 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_9ca064b0ba60(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3427 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3427 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_9ca8b1337b63(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 577 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 577 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_9cd9d604ccb1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3384 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3384 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_9d00d78ae7a1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2239 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 2239 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_9d72a3c1e077(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 815 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 815 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::RemoveVirtualScreen" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_9d8455ae8ff5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 566 and
  fc.getLocation().getStartColumn() = 45 and
  fc.getLocation().getEndLine() = 566 and
  fc.getLocation().getEndColumn() = 54 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_9ecedf434bce(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2668 and
  fc.getLocation().getStartColumn() = 55 and
  fc.getLocation().getEndLine() = 2668 and
  fc.getLocation().getEndColumn() = 63 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_9ee8b392d213(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 592 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 592 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_9f105b973dfe(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1139 and
  fc.getLocation().getStartColumn() = 74 and
  fc.getLocation().getEndLine() = 1139 and
  fc.getLocation().getEndColumn() = 83 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_9f7e768ab04d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1451 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1451 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_9fae2c84d0e0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 655 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 655 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_9fccf4b3a526(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 915 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 915 and
  fc.getLocation().getEndColumn() = 26 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_a068c25e2e69(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1279 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 1279 and
  fc.getLocation().getEndColumn() = 43 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::RegisterTransactionDataCallback" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tuint64_tsptr<RSITransactionDataCallback>"
}

predicate matchesCandidate_a1c114b4b21e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 451 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 451 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_a299fe8afc57(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 701 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 701 and
  fc.getLocation().getEndColumn() = 45 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_a29d2113d7fc(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2303 and
  fc.getLocation().getStartColumn() = 75 and
  fc.getLocation().getEndLine() = 2303 and
  fc.getLocation().getEndColumn() = 83 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_a2cf8aec9115(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2029 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2029 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_a2d871dc0c06(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_frame_rate_linker_expected_fps_update_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 40 and
  fc.getLocation().getStartColumn() = 84 and
  fc.getLocation().getEndLine() = 40 and
  fc.getLocation().getEndColumn() = 92 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_a31c3a346bc5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1241 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 1241 and
  fc.getLocation().getEndColumn() = 29 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::SetLayerTopForHWC" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdbooluint32_t"
}

predicate matchesCandidate_a362ce01b769(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 728 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 728 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_a379dcef374b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2015 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 2015 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_a3b2375fd9d1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2543 and
  fc.getLocation().getStartColumn() = 59 and
  fc.getLocation().getEndLine() = 2543 and
  fc.getLocation().getEndColumn() = 68 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_a3c6519ba16f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1174 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1174 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_a3d1ff69c5d6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 517 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 517 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_a48877416a4f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 462 and
  fc.getLocation().getStartColumn() = 51 and
  fc.getLocation().getEndLine() = 462 and
  fc.getLocation().getEndColumn() = 58 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_a499dcd7a9a4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3108 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3108 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_a4fcfcae1221(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 749 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 749 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_a5943f50f3fa(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 767 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 767 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetMirrorScreenVisibleRect" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdconst <error-type> &bool"
}

predicate matchesCandidate_a5cbea6e4206(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_transaction_data_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 42 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 42 and
  fc.getLocation().getEndColumn() = 26 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSITransactionDataCallback::OnAfterProcess" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tuint64_t"
}

predicate matchesCandidate_a630d6adc4da(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2631 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2631 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_a64f4f7418b7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 756 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 756 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_a6abbeb04de7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3481 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3481 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_a6cef013bc46(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1560 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1560 and
  fc.getLocation().getEndColumn() = 63 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::SetLogicalCameraRotationCorrection" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdScreenRotation"
}

predicate matchesCandidate_a6da256abe8f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2084 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2084 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_a7d80d109d2a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 790 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 790 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_a805c15f95af(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1403 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1403 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_a819ac1044cf(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1680 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 1680 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetVirtualMirrorScreenScaleMode" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdScreenScaleMode"
}

predicate matchesCandidate_a8632d4b82a5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1160 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1160 and
  fc.getLocation().getEndColumn() = 51 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetRogScreenResolution" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIduint32_t &uint32_t &"
}

predicate matchesCandidate_a8b198112a6f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/screen_supported_hdr_formats_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 53 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 53 and
  fc.getLocation().getEndColumn() = 45 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIScreenSupportedHdrFormatsCallback::OnScreenSupportedHDRFormatsUpdate" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdvector<ScreenHDRFormat, allocator<ScreenHDRFormat>> &"
}

predicate matchesCandidate_a92e716e82a9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1641 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1641 and
  fc.getLocation().getEndColumn() = 54 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_a93ff8aeb00a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 820 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 820 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_a965ca3aa6bf(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2668 and
  fc.getLocation().getStartColumn() = 84 and
  fc.getLocation().getEndLine() = 2668 and
  fc.getLocation().getEndColumn() = 92 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_a9ba4991a7df(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3433 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3433 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_aa4d76c9dbcf(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1246 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1246 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_aa8e289e7e5e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1359 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1359 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_ab1e13c2a970(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/composer/vsync/src/vsync_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 120 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 120 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_ab901c3349b0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 424 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 424 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt16" and
  orderedParameterTypes(fc.getTarget()) = "int16_t &"
}

predicate matchesCandidate_abb45a0f6c82(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 808 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 808 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_ac294672ffe1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2308 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 2308 and
  fc.getLocation().getEndColumn() = 27 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenOffset" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdint32_tint32_t"
}

predicate matchesCandidate_aca8c9d9a698(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1832 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1832 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_acc3b65632d0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 886 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 886 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_add1beafd1f4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3007 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3007 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_ade1055382a3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 410 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 410 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_ae65d20579fa(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 447 and
  fc.getLocation().getStartColumn() = 43 and
  fc.getLocation().getEndLine() = 447 and
  fc.getLocation().getEndColumn() = 43 and
  fc.getTarget().getQualifiedName() = "std::vector<unsigned long, allocator<unsigned long>>::operator[]" and
  orderedParameterTypes(fc.getTarget()) = "size_type"
}

predicate matchesCandidate_ae86a8e3ffef(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1273 and
  fc.getLocation().getStartColumn() = 31 and
  fc.getLocation().getEndLine() = 1273 and
  fc.getLocation().getEndColumn() = 48 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetDualScreenState" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdDualScreenStatus"
}

predicate matchesCandidate_aef38647b9bd(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 941 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 941 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_af42aa89da4b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/surface_capture_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 63 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 63 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_af4a458aa29a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 319 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 319 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_af51dee088a3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1144 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1144 and
  fc.getLocation().getEndColumn() = 51 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetRogScreenResolution" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIduint32_tuint32_t"
}

predicate matchesCandidate_b0ab1ffd1f2c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 465 and
  fc.getLocation().getStartColumn() = 58 and
  fc.getLocation().getEndLine() = 465 and
  fc.getLocation().getEndColumn() = 67 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_b1143055ff8c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 763 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 763 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::SetHardwareEnabled" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdboolSelfDrawingNodeTypebool"
}

predicate matchesCandidate_b127f482b757(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1062 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1062 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_b1436d91ead3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3420 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3420 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_b29bc67604de(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 983 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 983 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_b2d5644887d0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 826 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 826 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_b2e1f2f6b52e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 308 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 308 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_b2f69102c19e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1860 and
  fc.getLocation().getStartColumn() = 84 and
  fc.getLocation().getEndLine() = 1860 and
  fc.getLocation().getEndColumn() = 92 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_b3af4d49a1bb(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 457 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 457 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_b3f7ed848bb5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1506 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1506 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_b4745116c076(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1620 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1620 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_b4a2c2cf421c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2363 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2363 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadFloat" and
  orderedParameterTypes(fc.getTarget()) = "float &"
}

predicate matchesCandidate_b4df0dfb058e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 269 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 269 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_b54d239f8758(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3308 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3308 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_b597561725cd(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1187 and
  fc.getLocation().getStartColumn() = 74 and
  fc.getLocation().getEndLine() = 1187 and
  fc.getLocation().getEndColumn() = 83 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_b5c4923f987c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2521 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 2521 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_b70f6b543836(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2164 and
  fc.getLocation().getStartColumn() = 25 and
  fc.getLocation().getEndLine() = 2164 and
  fc.getLocation().getEndColumn() = 40 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::RegisterTypeface" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tshared_ptr<Typeface> &"
}

predicate matchesCandidate_b7a4905740e7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 542 and
  fc.getLocation().getStartColumn() = 87 and
  fc.getLocation().getEndLine() = 542 and
  fc.getLocation().getEndColumn() = 94 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_b7aa9f03fc6b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1075 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1075 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_b7e8e94ac02a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/surface_capture_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 76 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 76 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_b7fcca796930(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 862 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 862 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_b82421c0cc54(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1283 and
  fc.getLocation().getStartColumn() = 53 and
  fc.getLocation().getEndLine() = 1283 and
  fc.getLocation().getEndColumn() = 60 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_b8fccbb13f69(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1537 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1537 and
  fc.getLocation().getEndColumn() = 69 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::UnRegisterSurfaceOcclusionChangeCallback" and
  orderedParameterTypes(fc.getTarget()) = "NodeId"
}

predicate matchesCandidate_b919c7348e51(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 855 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 855 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_b9903ca70f8d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/screen_change_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 35 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 35 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_b9e9e2af7064(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 993 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 993 and
  fc.getLocation().getEndColumn() = 37 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::UnregisterFrameRateLinker" and
  orderedParameterTypes(fc.getTarget()) = "FrameRateLinkerId"
}

predicate matchesCandidate_bba04282e958(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1696 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1696 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_bbb03957529d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1673 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1673 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_bbbca98a0469(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2281 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2281 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_bbe0a2518472(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1386 and
  fc.getLocation().getStartColumn() = 59 and
  fc.getLocation().getEndLine() = 1386 and
  fc.getLocation().getEndColumn() = 59 and
  fc.getTarget().getQualifiedName() = "std::vector<MemoryGraphic, allocator<MemoryGraphic>>::operator[]" and
  orderedParameterTypes(fc.getTarget()) = "size_type"
}

predicate matchesCandidate_bc1f969ac2d6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3341 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3341 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_bc6cf6403893(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 782 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 782 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_bc82ffc00442(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 639 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 639 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_be37d7685afe(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1375 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1375 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_beac50b20be9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 654 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 654 and
  fc.getLocation().getEndColumn() = 43 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::RegisterBufferAvailableListener" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdsptr<RSIBufferAvailableCallback>bool"
}

predicate matchesCandidate_beb01cdc0132(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1488 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 1488 and
  fc.getLocation().getEndColumn() = 45 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_bf0f1f9cd09e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3315 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3315 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_bf1b6d06332e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1139 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1139 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_bf1eaf83eac0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2245 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 2245 and
  fc.getLocation().getEndColumn() = 42 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenSkipFrameInterval" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tuint32_tint32_t &"
}

predicate matchesCandidate_bfbb5c92e279(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1076 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1076 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_bfd53100bc0a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1590 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1590 and
  fc.getLocation().getEndColumn() = 48 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenColorGamut" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdint32_t"
}

predicate matchesCandidate_c06875fc7ebe(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 621 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 621 and
  fc.getLocation().getEndColumn() = 39 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::RegisterBufferClearListener" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdsptr<RSIBufferClearCallback>"
}

predicate matchesCandidate_c0ed8013c5d6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 597 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 597 and
  fc.getLocation().getEndColumn() = 37 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetVirtualScreenBlackList" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdconst vector<unsigned long, allocator<unsigned long>> &"
}

predicate matchesCandidate_c1b2521872f6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 481 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 481 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_c1b3f060258d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 424 and
  fc.getLocation().getStartColumn() = 48 and
  fc.getLocation().getEndLine() = 424 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt16" and
  orderedParameterTypes(fc.getTarget()) = "int16_t &"
}

predicate matchesCandidate_c38f3c3c94c7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3025 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3025 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_c3d028769d9e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1493 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1493 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_c409464d507b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 728 and
  fc.getLocation().getStartColumn() = 65 and
  fc.getLocation().getEndLine() = 728 and
  fc.getLocation().getEndColumn() = 72 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_c434aea87198(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1860 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1860 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_c4554e2d29c1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 826 and
  fc.getLocation().getStartColumn() = 53 and
  fc.getLocation().getEndLine() = 826 and
  fc.getLocation().getEndColumn() = 62 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_c4e12457f9ad(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 768 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 768 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_c52091d466b7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 380 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 380 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_c55c1a9422fc(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 392 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 392 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_c6308d384ce7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2293 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 2293 and
  fc.getLocation().getEndColumn() = 35 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenActiveRect" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdconst <error-type> &uint32_t &"
}

predicate matchesCandidate_c7e036472e03(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/active_screen_id_changed_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 33 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 33 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_c806971dc9bb(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 361 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 361 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_c91f3e4f4f67(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1236 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1236 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_c95aeae82f64(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_first_frame_commit_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 35 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 35 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_c9a9c9334ebc(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2159 and
  fc.getLocation().getStartColumn() = 39 and
  fc.getLocation().getEndLine() = 2159 and
  fc.getLocation().getEndColumn() = 48 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_c9b0416b133e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1689 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1689 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_c9fb7ec56215(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2262 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 2262 and
  fc.getLocation().getEndColumn() = 39 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetVirtualScreenRefreshRate" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIduint32_tuint32_t &int32_t &"
}

predicate matchesCandidate_ca460a316498(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 638 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 638 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_ca6ac64e4e25(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1434 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1434 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_caad23b48e29(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2090 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 2090 and
  fc.getLocation().getEndColumn() = 48 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenColorSpace" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIderror"
}

predicate matchesCandidate_cb1b6cd188d7(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 608 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 608 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_cb3adab16b73(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 542 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 542 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_cb699fe926cb(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1949 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1949 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_cbbba3dde70b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2643 and
  fc.getLocation().getStartColumn() = 48 and
  fc.getLocation().getEndLine() = 2643 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_cbd377493e60(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1860 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1860 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_ccc626b98964(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2768 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2768 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_ccdc271749b3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/composer/vsync/src/vsync_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 115 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 115 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_cdf98ece53e1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_connect_to_render_process_stub.cpp" and
  fc.getLocation().getStartLine() = 42 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 42 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_ce40015793fb(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1695 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1695 and
  fc.getLocation().getEndColumn() = 46 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenGamutMap" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdScreenGamutMap &"
}

predicate matchesCandidate_cf9ae457a6ea(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3120 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3120 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_d093bcff7d28(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 826 and
  fc.getLocation().getStartColumn() = 80 and
  fc.getLocation().getEndLine() = 826 and
  fc.getLocation().getEndColumn() = 89 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_d0a1475fd9ef(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 970 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 970 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_d0cdf15ead1d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3367 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3367 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_d166dfd911cf(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3469 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3469 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_d1bd429a0514(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 541 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 541 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_d25264ce8b55(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2690 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 2690 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_d2b80a2da667(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 803 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 803 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_d327e6165146(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2061 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 2061 and
  fc.getLocation().getEndColumn() = 48 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenColorSpace" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId<error-type> &"
}

predicate matchesCandidate_d328fb467fde(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_surface_buffer_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 33 and
  fc.getLocation().getStartColumn() = 33 and
  fc.getLocation().getEndLine() = 33 and
  fc.getLocation().getEndColumn() = 42 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_d374e8e164b9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 433 and
  fc.getLocation().getStartColumn() = 65 and
  fc.getLocation().getEndLine() = 433 and
  fc.getLocation().getEndColumn() = 75 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_d38be7d98b2f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_connect_to_render_process_stub.cpp" and
  fc.getLocation().getStartLine() = 63 and
  fc.getLocation().getStartColumn() = 55 and
  fc.getLocation().getEndLine() = 63 and
  fc.getLocation().getEndColumn() = 76 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIConnectToRenderProcess::CreateRenderConnection" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tconst sptr<RSIConnectionToken> &bool"
}

predicate matchesCandidate_d399935fe921(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2631 and
  fc.getLocation().getStartColumn() = 48 and
  fc.getLocation().getEndLine() = 2631 and
  fc.getLocation().getEndColumn() = 57 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_d46fcb96b623(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3151 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3151 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_d4ad6cb7ce74(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 564 and
  fc.getLocation().getStartColumn() = 22 and
  fc.getLocation().getEndLine() = 564 and
  fc.getLocation().getEndColumn() = 28 and
  fc.getTarget().getQualifiedName() = "std::vector<sptr<Surface>, allocator<sptr<Surface>>>::reserve" and
  orderedParameterTypes(fc.getTarget()) = "size_type"
}

predicate matchesCandidate_d541cd0558cb(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 480 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 480 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "std::vector<basic_string<char16_t, char_traits<char16_t>, allocator<char16_t>>, allocator<basic_string<char16_t, char_traits<char16_t>, allocator<char16_t>>>>::operator[]" and
  orderedParameterTypes(fc.getTarget()) = "size_type"
}

predicate matchesCandidate_d57cc9df7c28(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2303 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 2303 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_d5841f23d3fb(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1297 and
  fc.getLocation().getStartColumn() = 24 and
  fc.getLocation().getEndLine() = 1297 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_d5d1786d6391(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1394 and
  fc.getLocation().getStartColumn() = 48 and
  fc.getLocation().getEndLine() = 1394 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint8" and
  orderedParameterTypes(fc.getTarget()) = "uint8_t &"
}

predicate matchesCandidate_d7bf216bdf86(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 523 and
  fc.getLocation().getStartColumn() = 67 and
  fc.getLocation().getEndLine() = 523 and
  fc.getLocation().getEndColumn() = 75 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_d83ab7e8ac1c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_surface_buffer_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 36 and
  fc.getLocation().getStartColumn() = 39 and
  fc.getLocation().getEndLine() = 36 and
  fc.getLocation().getEndColumn() = 46 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_d84d5ba6b155(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1610 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1610 and
  fc.getLocation().getEndColumn() = 46 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetScreenGamutMap" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdScreenGamutMap"
}

predicate matchesCandidate_d9d277c94cca(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1203 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1203 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_da5289078669(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_transaction_data_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 35 and
  fc.getLocation().getStartColumn() = 33 and
  fc.getLocation().getEndLine() = 35 and
  fc.getLocation().getEndColumn() = 42 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_dac5462882a0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1703 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1703 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_dae67f072d80(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_frame_rate_linker_expected_fps_update_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 40 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 40 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_db37c2890276(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/surface_capture_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 89 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 89 and
  fc.getLocation().getEndColumn() = 28 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSISurfaceCaptureCallback::OnSurfaceCapture" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdconst RSSurfaceCaptureConfig &PixelMap *CaptureErrorPixelMap *"
}

predicate matchesCandidate_db7b3366562d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3325 and
  fc.getLocation().getStartColumn() = 52 and
  fc.getLocation().getEndLine() = 3325 and
  fc.getLocation().getEndColumn() = 61 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_dc6d48128ba1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1289 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 1289 and
  fc.getLocation().getEndColumn() = 29 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::ClearUifirstCache" and
  orderedParameterTypes(fc.getTarget()) = "NodeId"
}

predicate matchesCandidate_dc83302beb77(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2183 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2183 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_dcf0308001ed(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1991 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1991 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_dd4680285b42(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 972 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 972 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::TakeUICaptureInRange" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdsptr<RSISurfaceCaptureCallback>const RSSurfaceCaptureConfig &RSSurfaceCapturePermissions"
}

predicate matchesCandidate_dd70b89bb0a5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 575 and
  fc.getLocation().getStartColumn() = 52 and
  fc.getLocation().getEndLine() = 575 and
  fc.getLocation().getEndColumn() = 60 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_dd8f3a6a163f(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1058 and
  fc.getLocation().getStartColumn() = 19 and
  fc.getLocation().getEndLine() = 1058 and
  fc.getLocation().getEndColumn() = 50 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::TakeSurfaceCaptureWithAllWindows" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdsptr<RSISurfaceCaptureCallback>const RSSurfaceCaptureConfig &boolRSSurfaceCapturePermissions"
}

predicate matchesCandidate_ddc95d290c50(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 536 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 536 and
  fc.getLocation().getEndColumn() = 52 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::AddVirtualScreenSurface" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdconst vector<SurfaceRegionConfig, allocator<SurfaceRegionConfig>> &"
}

predicate matchesCandidate_de1e4ee66635(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 545 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 545 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_df3f69c50b25(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2209 and
  fc.getLocation().getStartColumn() = 35 and
  fc.getLocation().getEndLine() = 2209 and
  fc.getLocation().getEndColumn() = 44 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_df7583b86b27(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2381 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 2381 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_e01d5f6f4e41(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 375 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 375 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_e06689e4b27a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1814 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1814 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_e093c645c903(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 653 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 653 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_e1ac4a85fa37(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 541 and
  fc.getLocation().getStartColumn() = 81 and
  fc.getLocation().getEndLine() = 541 and
  fc.getLocation().getEndColumn() = 88 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_e220f37c2138(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 629 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 629 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_e2bb3f4655a6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3196 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 3196 and
  fc.getLocation().getEndColumn() = 35 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_e2c0a09c9e70(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 523 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 523 and
  fc.getLocation().getEndColumn() = 35 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_e3013011d0de(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1600 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1600 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_e36e845d0c8b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 626 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 626 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_e3d0d602b7d9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1406 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1406 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_e4216962d2cf(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1667 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1667 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_e43b32be264d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 238 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 238 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_e446330d855d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/composer/vsync/src/vsync_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 94 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 94 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_e447d3e5e989(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1025 and
  fc.getLocation().getStartColumn() = 42 and
  fc.getLocation().getEndLine() = 1025 and
  fc.getLocation().getEndColumn() = 71 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenSupportedRefreshRates" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_e45b3e3bc068(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3500 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3500 and
  fc.getLocation().getEndColumn() = 33 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::WriteUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_e55da18084d1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/screen_change_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 55 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 55 and
  fc.getLocation().getEndColumn() = 27 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIScreenChangeCallback::OnScreenChanged" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdScreenEventScreenChangeReasonsptr<IRemoteObject>"
}

predicate matchesCandidate_e568992eddaa(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1015 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 1015 and
  fc.getLocation().getEndColumn() = 38 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::SetWindowFreezeImmediately" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdboolsptr<RSISurfaceCaptureCallback>const RSSurfaceCaptureConfig &const RSSurfaceCaptureBlurParam &"
}

predicate matchesCandidate_e6e5f137a710(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1363 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1363 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_e75eea6a70ec(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 957 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 957 and
  fc.getLocation().getEndColumn() = 26 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_e7841fb58457(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2643 and
  fc.getLocation().getStartColumn() = 74 and
  fc.getLocation().getEndLine() = 2643 and
  fc.getLocation().getEndColumn() = 83 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_e7c4f8095080(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1446 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1446 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_e8ee47848270(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 672 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 672 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_e9791820de2a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 932 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 932 and
  fc.getLocation().getEndColumn() = 55 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_e9ecab692c11(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/dfx/rs_dump_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 33 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 33 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_ea08c07f65f6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3445 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3445 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_ea682a4bb962(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 424 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 424 and
  fc.getLocation().getEndColumn() = 58 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetConnectToRenderToken" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_eabb5026e034(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1262 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1262 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_ec72973956b6(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1246 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1246 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_eca072fd401d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 114 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 114 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_eca43506ecfa(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1560 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1560 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_ed542e34e261(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 555 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 555 and
  fc.getLocation().getEndColumn() = 45 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_ed62a8c0d9cb(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1819 and
  fc.getLocation().getStartColumn() = 89 and
  fc.getLocation().getEndLine() = 1819 and
  fc.getLocation().getEndColumn() = 97 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_edad843c5173(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1513 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1513 and
  fc.getLocation().getEndColumn() = 58 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenSupportedColorGamuts" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdvector<ScreenColorGamut, allocator<ScreenColorGamut>> &"
}

predicate matchesCandidate_ee8ca0eb30e9(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 707 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 707 and
  fc.getLocation().getEndColumn() = 66 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetVirtualScreenSecurityExemptionList" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdconst vector<unsigned long, allocator<unsigned long>> &"
}

predicate matchesCandidate_eeb9143fe84c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2334 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2334 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_eec0d899a8a1(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1737 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1737 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_eeddd0d30834(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3206 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3206 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_efa221e784be(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2131 and
  fc.getLocation().getStartColumn() = 35 and
  fc.getLocation().getEndLine() = 2131 and
  fc.getLocation().getEndColumn() = 44 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_f05eb1b6a910(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2558 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2558 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_f0e5006a913c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2453 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2453 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_f0e5f5f37ce4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 926 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 926 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_f1090778e3ab(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2542 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2542 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_f20731eb37e4(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 452 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 452 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_f237d39b0666(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1176 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1176 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetPhysicalScreenResolution" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIduint32_tuint32_t"
}

predicate matchesCandidate_f26b04c610f5(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 659 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 659 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIServiceToRenderConnection::UnRegisterTypeface" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_f3dc8fe4afba(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 998 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 998 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_f480d0683eb2(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1881 and
  fc.getLocation().getStartColumn() = 30 and
  fc.getLocation().getEndLine() = 1881 and
  fc.getLocation().getEndColumn() = 51 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenHDRCapability" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdRSScreenHDRCapability &"
}

predicate matchesCandidate_f4b6e9bf40ae(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1620 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 1620 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_f52bb6e41828(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3205 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3205 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_f5b6d98855d3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1171 and
  fc.getLocation().getStartColumn() = 74 and
  fc.getLocation().getEndLine() = 1171 and
  fc.getLocation().getEndColumn() = 83 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_f5ee058f41e8(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1155 and
  fc.getLocation().getStartColumn() = 27 and
  fc.getLocation().getEndLine() = 1155 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_f64aa341c75c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/screen_switching_notify_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 33 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 33 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_f66f6f6de789(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1426 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 1426 and
  fc.getLocation().getEndColumn() = 36 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenPowerStatus" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tuint32_t &"
}

predicate matchesCandidate_f684e6709474(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3083 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3083 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_f6cf5b77e43e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1190 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1190 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_f6d481651905(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1025 and
  fc.getLocation().getStartColumn() = 42 and
  fc.getLocation().getEndLine() = 1025 and
  fc.getLocation().getEndColumn() = 71 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetScreenSupportedRefreshRates" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_f6d8696a52a3(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 844 and
  fc.getLocation().getStartColumn() = 54 and
  fc.getLocation().getEndLine() = 844 and
  fc.getLocation().getEndColumn() = 61 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_f7ae34db028c(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 320 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 320 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_f7bb3f1b0068(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1305 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1305 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_f7c5607e34c2(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1928 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1928 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_f8881bffb6b0(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2679 and
  fc.getLocation().getStartColumn() = 54 and
  fc.getLocation().getEndLine() = 2679 and
  fc.getLocation().getEndColumn() = 61 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_f895701a49ae(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1549 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1549 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_f906ab5abc7d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1729 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1729 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_f99434e839ab(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 714 and
  fc.getLocation().getStartColumn() = 17 and
  fc.getLocation().getEndLine() = 714 and
  fc.getLocation().getEndColumn() = 27 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToRenderConnection::GetPixelmap" and
  orderedParameterTypes(fc.getTarget()) = "NodeIdshared_ptr<PixelMap>const Rect *shared_ptr<DrawCmdList>bool &"
}

predicate matchesCandidate_f9b2091ebe07(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 748 and
  fc.getLocation().getStartColumn() = 36 and
  fc.getLocation().getEndLine() = 748 and
  fc.getLocation().getEndColumn() = 45 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::ExtractPid" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t"
}

predicate matchesCandidate_fa1bf5f43c88(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3051 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 3051 and
  fc.getLocation().getEndColumn() = 34 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::SetVirtualScreenStatus" and
  orderedParameterTypes(fc.getTarget()) = "ScreenIdVirtualScreenStatusbool &"
}

predicate matchesCandidate_fad810e3360e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2132 and
  fc.getLocation().getStartColumn() = 54 and
  fc.getLocation().getEndLine() = 2132 and
  fc.getLocation().getEndColumn() = 64 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSTypefaceCache::HasTypeface" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tuint32_t"
}

predicate matchesCandidate_fb37b6bce038(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1189 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1189 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_fb89aef63d0d(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/rs_first_frame_commit_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 45 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 45 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIFirstFrameCommitCallback::OnFirstFrameCommit" and
  orderedParameterTypes(fc.getTarget()) = "uint64_tint64_t"
}

predicate matchesCandidate_fcd0ce0def18(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_process/transaction/zidl/rs_service_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 912 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 912 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_fcf9f880515b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3040 and
  fc.getLocation().getStartColumn() = 47 and
  fc.getLocation().getEndLine() = 3040 and
  fc.getLocation().getEndColumn() = 56 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_fd0fd381cc3b(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3062 and
  fc.getLocation().getStartColumn() = 56 and
  fc.getLocation().getEndLine() = 3062 and
  fc.getLocation().getEndColumn() = 65 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_fd190548c214(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1922 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 1922 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint64" and
  orderedParameterTypes(fc.getTarget()) = "uint64_t &"
}

predicate matchesCandidate_fd9f2b298cff(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 505 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 505 and
  fc.getLocation().getEndColumn() = 30 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadBool" and
  orderedParameterTypes(fc.getTarget()) = "bool &"
}

predicate matchesCandidate_fe4b1b525fc2(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 1310 and
  fc.getLocation().getStartColumn() = 65 and
  fc.getLocation().getEndLine() = 1310 and
  fc.getLocation().getEndColumn() = 90 and
  fc.getTarget().getQualifiedName() = "OHOS::Rosen::RSIClientToServiceConnection::GetVirtualScreenResolution" and
  orderedParameterTypes(fc.getTarget()) = "ScreenId"
}

predicate matchesCandidate_feaf7e3d2654(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 2594 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 2594 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadUint32" and
  orderedParameterTypes(fc.getTarget()) = "uint32_t &"
}

predicate matchesCandidate_ff547eedc55e(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 3439 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 3439 and
  fc.getLocation().getEndColumn() = 32 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadString" and
  orderedParameterTypes(fc.getTarget()) = "string &"
}

predicate matchesCandidate_ffc6922b73a2(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() = 814 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 814 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate matchesCandidate_ffc8141be6ec(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() = "modules/render_service_base/src/ipc_callbacks/hgm_config_change_callback_stub.cpp" and
  fc.getLocation().getStartLine() = 46 and
  fc.getLocation().getStartColumn() = 23 and
  fc.getLocation().getEndLine() = 46 and
  fc.getLocation().getEndColumn() = 31 and
  fc.getTarget().getQualifiedName() = "OHOS::Parcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate isSiblingSourceCall(FunctionCall fc) {
  matchesCandidate_00304ed58fdb(fc)  or matchesCandidate_0076e5144ed5(fc)  or matchesCandidate_00de77fa6722(fc)  or matchesCandidate_0194a1272fb3(fc)  or matchesCandidate_01ae50eae8d7(fc)  or matchesCandidate_020313e4674e(fc)  or matchesCandidate_024639b49991(fc)  or matchesCandidate_034cf0ff5a9c(fc)  or matchesCandidate_0526319eabc7(fc)  or matchesCandidate_053c96ab6292(fc)  or matchesCandidate_061c72724d04(fc)  or matchesCandidate_0654f458a711(fc)  or matchesCandidate_069e169556b3(fc)  or matchesCandidate_071d07753e20(fc)  or matchesCandidate_07223bf92cbe(fc)  or matchesCandidate_073a9136b3f7(fc)  or matchesCandidate_0767d2205a06(fc)  or matchesCandidate_07c6c4e24d04(fc)  or matchesCandidate_0835e291e0ba(fc)  or matchesCandidate_08d0031422aa(fc)  or matchesCandidate_0a6a78ef0e21(fc)  or matchesCandidate_0aa8abf4a07b(fc)  or matchesCandidate_0b2a9d7ef1ab(fc)  or matchesCandidate_0b425d1a46fc(fc)  or matchesCandidate_0c27728f18ee(fc)  or matchesCandidate_0cfaac296842(fc)  or matchesCandidate_0ee1dd8d7a34(fc)  or matchesCandidate_0f14af56baa6(fc)  or matchesCandidate_1117cb4b4fb3(fc)  or matchesCandidate_116c840033d6(fc)  or matchesCandidate_11b1d1f0fe7e(fc)  or matchesCandidate_11f6ba3256e1(fc)  or matchesCandidate_142eb05e2943(fc)  or matchesCandidate_147a36cb8694(fc)  or matchesCandidate_157030d0f78c(fc)  or matchesCandidate_159c6159cc1b(fc)  or matchesCandidate_162482ecad8d(fc)  or matchesCandidate_168f4df704ed(fc)  or matchesCandidate_1770dc22d0ab(fc)  or matchesCandidate_17eeb281e587(fc)  or matchesCandidate_17fd60d7bb07(fc)  or matchesCandidate_180c8835683a(fc)  or matchesCandidate_182e054ce792(fc)  or matchesCandidate_18431986fca5(fc)  or matchesCandidate_18b6e934cc47(fc)  or matchesCandidate_18bcb3a26aec(fc)  or matchesCandidate_19b15b86a3ea(fc)  or matchesCandidate_19fecbc3c27f(fc)  or matchesCandidate_19fff280fa41(fc)  or matchesCandidate_1a5ccbac27a0(fc)  or matchesCandidate_1b289d1f6ccc(fc)  or matchesCandidate_1b52b8c6d6dc(fc)  or matchesCandidate_1be55d705aca(fc)  or matchesCandidate_1c1452e0ee82(fc)  or matchesCandidate_1c6098559c57(fc)  or matchesCandidate_1cd324c8cbc8(fc)  or matchesCandidate_1d07423a5dee(fc)  or matchesCandidate_1e6e7a8fce23(fc)  or matchesCandidate_2056cc6c5d44(fc)  or matchesCandidate_20d4da449b82(fc)  or matchesCandidate_2222993dcd51(fc)  or matchesCandidate_227655739a60(fc)  or matchesCandidate_22ae96f23f22(fc)  or matchesCandidate_23ce5ae74d34(fc)  or matchesCandidate_2426f6f40d2b(fc)  or matchesCandidate_2464d6dad3b9(fc)  or matchesCandidate_24ff8d212219(fc)  or matchesCandidate_26f0aeac8b4d(fc)  or matchesCandidate_2717c0b7309a(fc)  or matchesCandidate_27dcc84beeac(fc)  or matchesCandidate_2827e967edec(fc)  or matchesCandidate_28739086c942(fc)  or matchesCandidate_29584b6178c1(fc)  or matchesCandidate_2993ce07f128(fc)  or matchesCandidate_29cc0cf0325c(fc)  or matchesCandidate_2a1c5695f270(fc)  or matchesCandidate_2adfbd42f429(fc)  or matchesCandidate_2b21b6172675(fc)  or matchesCandidate_2b73720bf760(fc)  or matchesCandidate_2c97cd1609c6(fc)  or matchesCandidate_2d1327dc608f(fc)  or matchesCandidate_2d249f0732d6(fc)  or matchesCandidate_2d25153b947c(fc)  or matchesCandidate_2d666d8bcf2d(fc)  or matchesCandidate_2dcf06b3ad2f(fc)  or matchesCandidate_2dfd199f3af6(fc)  or matchesCandidate_2f8a307de2d4(fc)  or matchesCandidate_306b80b1a9f7(fc)  or matchesCandidate_3084942673d0(fc)  or matchesCandidate_3138da31742b(fc)  or matchesCandidate_31411e8e78ac(fc)  or matchesCandidate_319a2278047e(fc)  or matchesCandidate_31f3450d527c(fc)  or matchesCandidate_32851cc1afe0(fc)  or matchesCandidate_32c9688b5bd0(fc)  or matchesCandidate_3343500e4b22(fc)  or matchesCandidate_33b642da1431(fc)  or matchesCandidate_33d016621a0d(fc)  or matchesCandidate_34997a34da26(fc)  or matchesCandidate_349d785ed7b0(fc)  or matchesCandidate_34abea79631f(fc)  or matchesCandidate_34e7d807e131(fc)  or matchesCandidate_34f52d29b3a4(fc)  or matchesCandidate_351b8cd26e54(fc)  or matchesCandidate_35aff470cb60(fc)  or matchesCandidate_37150959a28b(fc)  or matchesCandidate_38ade75db23d(fc)  or matchesCandidate_39e04ed2889b(fc)  or matchesCandidate_3abc349867d5(fc)  or matchesCandidate_3c4c3e7d860a(fc)  or matchesCandidate_3d99937ea796(fc)  or matchesCandidate_3e9b31b22f30(fc)  or matchesCandidate_3f05ecd2a3eb(fc)  or matchesCandidate_3f6967e87bd4(fc)  or matchesCandidate_3fb4a91e21ec(fc)  or matchesCandidate_4080e5ffac6e(fc)  or matchesCandidate_40bcfaa02003(fc)  or matchesCandidate_40f94a13862a(fc)  or matchesCandidate_415ea99aff69(fc)  or matchesCandidate_426d74e29d12(fc)  or matchesCandidate_42b7f4476e0e(fc)  or matchesCandidate_4366a9797c4d(fc)  or matchesCandidate_440b3ca61049(fc)  or matchesCandidate_4424bccace00(fc)  or matchesCandidate_443e507918bb(fc)  or matchesCandidate_4673ebfee7d8(fc)  or matchesCandidate_46acc46c7f38(fc)  or matchesCandidate_486c3d9e3e4d(fc)  or matchesCandidate_48f5bef1bcbd(fc)  or matchesCandidate_48fa55537307(fc)  or matchesCandidate_493575817ed6(fc)  or matchesCandidate_496744f5d147(fc)  or matchesCandidate_4a96fffa2b11(fc)  or matchesCandidate_4ab7021c57ae(fc)  or matchesCandidate_4b0f2fdb6535(fc)  or matchesCandidate_4b155afdc65b(fc)  or matchesCandidate_4bb493e51f34(fc)  or matchesCandidate_4c248e85f246(fc)  or matchesCandidate_4cc5dbacefd9(fc)  or matchesCandidate_4d17acf3be18(fc)  or matchesCandidate_4da1f1fb66c0(fc)  or matchesCandidate_4db9f15475c4(fc)  or matchesCandidate_4e3b61c6059e(fc)  or matchesCandidate_4e744985d278(fc)  or matchesCandidate_4f9d2d130ece(fc)  or matchesCandidate_5073873e6227(fc)  or matchesCandidate_5201f0ffdd92(fc)  or matchesCandidate_526ed9987710(fc)  or matchesCandidate_53cf1e2ecde6(fc)  or matchesCandidate_54aec4aa9936(fc)  or matchesCandidate_552e90256803(fc)  or matchesCandidate_55a2bc37af24(fc)  or matchesCandidate_566ff7c252b2(fc)  or matchesCandidate_56b7c773ce07(fc)  or matchesCandidate_57da0203593d(fc)  or matchesCandidate_580c580069d7(fc)  or matchesCandidate_58902c6f8938(fc)  or matchesCandidate_58dfb6063740(fc)  or matchesCandidate_59d3107a69a3(fc)  or matchesCandidate_5a34f47555b6(fc)  or matchesCandidate_5bc0cba9c5f5(fc)  or matchesCandidate_5bfab055c606(fc)  or matchesCandidate_5c74647b05d7(fc)  or matchesCandidate_5f0c74fd6957(fc)  or matchesCandidate_5f2c633d94ee(fc)  or matchesCandidate_604b0bb01afa(fc)  or matchesCandidate_605630abcc79(fc)  or matchesCandidate_60f26c4680d5(fc)  or matchesCandidate_6108396210f1(fc)  or matchesCandidate_61777d0015b9(fc)  or matchesCandidate_6205d4249746(fc)  or matchesCandidate_63544ec4e079(fc)  or matchesCandidate_638ecb475f62(fc)  or matchesCandidate_6476c4f50648(fc)  or matchesCandidate_64c61259a182(fc)  or matchesCandidate_65318fb3ade2(fc)  or matchesCandidate_65e602418244(fc)  or matchesCandidate_66e42c3f768d(fc)  or matchesCandidate_6a58c2bbae0a(fc)  or matchesCandidate_6a5f44d381d7(fc)  or matchesCandidate_6aa2e6347ec3(fc)  or matchesCandidate_6b5c97c041aa(fc)  or matchesCandidate_6bfbd4acc969(fc)  or matchesCandidate_6c308e91a490(fc)  or matchesCandidate_6d7a3e025b97(fc)  or matchesCandidate_6dc2fc40416a(fc)  or matchesCandidate_6dddafcb14bb(fc)  or matchesCandidate_6e189db7c8e3(fc)  or matchesCandidate_6f9e90150313(fc)  or matchesCandidate_705e74778971(fc)  or matchesCandidate_7069f02bc4c1(fc)  or matchesCandidate_7115fab320c5(fc)  or matchesCandidate_71846db7444d(fc)  or matchesCandidate_719718ae3403(fc)  or matchesCandidate_720b62e246e8(fc)  or matchesCandidate_7302bbce4a61(fc)  or matchesCandidate_7419156631bd(fc)  or matchesCandidate_747776c81923(fc)  or matchesCandidate_74eec7ca3120(fc)  or matchesCandidate_76157e15fbf9(fc)  or matchesCandidate_76d39b5e6c90(fc)  or matchesCandidate_770db2739812(fc)  or matchesCandidate_781188c5b0de(fc)  or matchesCandidate_781833c14e01(fc)  or matchesCandidate_7848a480401f(fc)  or matchesCandidate_787dc8180ae0(fc)  or matchesCandidate_788e6bb14172(fc)  or matchesCandidate_78b7433dcb6d(fc)  or matchesCandidate_78cf002517e8(fc)  or matchesCandidate_79a0cc3bdb8c(fc)  or matchesCandidate_7a6aa31e775f(fc)  or matchesCandidate_7a859bfd5b13(fc)  or matchesCandidate_7bb927a80249(fc)  or matchesCandidate_7c078a9f9d21(fc)  or matchesCandidate_7c41f29be824(fc)  or matchesCandidate_7cf8a2f39bb3(fc)  or matchesCandidate_7d5edcaa1056(fc)  or matchesCandidate_7d752d56dc24(fc)  or matchesCandidate_7e63f9df9724(fc)  or matchesCandidate_7eed9c43305a(fc)  or matchesCandidate_7f3087ed5e31(fc)  or matchesCandidate_7f650776b91d(fc)  or matchesCandidate_7f6e36cc5c66(fc)  or matchesCandidate_801a34c8399f(fc)  or matchesCandidate_80534bd92197(fc)  or matchesCandidate_81245c01f5be(fc)  or matchesCandidate_827d6cbe32e0(fc)  or matchesCandidate_82fc25bca7ff(fc)  or matchesCandidate_83d6ce5a2a91(fc)  or matchesCandidate_83e637dc51c5(fc)  or matchesCandidate_847b153fb914(fc)  or matchesCandidate_86cd4b762319(fc)  or matchesCandidate_87f0f7473eb8(fc)  or matchesCandidate_880619aa5fa9(fc)  or matchesCandidate_894e7801c6bc(fc)  or matchesCandidate_8a2cfbbad619(fc)  or matchesCandidate_8a73f343a98c(fc)  or matchesCandidate_8ae0abe4b0ce(fc)  or matchesCandidate_8b1d784259ac(fc)  or matchesCandidate_8b79d9518491(fc)  or matchesCandidate_8c3c0a1b2049(fc)  or matchesCandidate_8c9a69408dd9(fc)  or matchesCandidate_8d6e521058ec(fc)  or matchesCandidate_8dc97abedbf4(fc)  or matchesCandidate_8df6dd16b4b7(fc)  or matchesCandidate_8e0abb922d59(fc)  or matchesCandidate_8e0dc037f9c1(fc)  or matchesCandidate_8f77ca75bfe0(fc)  or matchesCandidate_9049e59926f8(fc)  or matchesCandidate_917daf314c92(fc)  or matchesCandidate_91eff1c9619b(fc)  or matchesCandidate_92bba19f38c6(fc)  or matchesCandidate_92d9aeb44493(fc)  or matchesCandidate_942b9ebbc2c8(fc)  or matchesCandidate_94ecfe9a9d94(fc)  or matchesCandidate_950d82f3c98b(fc)  or matchesCandidate_9573fc4a66d5(fc)  or matchesCandidate_95c993a7ce52(fc)  or matchesCandidate_972c4c9d7f96(fc)  or matchesCandidate_9776874786a9(fc)  or matchesCandidate_97ed48c79481(fc)  or matchesCandidate_9823df5db8e2(fc)  or matchesCandidate_98f474da8ce4(fc)  or matchesCandidate_99f9cb1b7521(fc)  or matchesCandidate_9a0dd2e3e6b1(fc)  or matchesCandidate_9a64a7a4f1db(fc)  or matchesCandidate_9a7ebc21bee0(fc)  or matchesCandidate_9b10e520afb0(fc)  or matchesCandidate_9c4fa65482cc(fc)  or matchesCandidate_9ca064b0ba60(fc)  or matchesCandidate_9ca8b1337b63(fc)  or matchesCandidate_9cd9d604ccb1(fc)  or matchesCandidate_9d00d78ae7a1(fc)  or matchesCandidate_9ecedf434bce(fc)  or matchesCandidate_9ee8b392d213(fc)  or matchesCandidate_9f105b973dfe(fc)  or matchesCandidate_9f7e768ab04d(fc)  or matchesCandidate_9fae2c84d0e0(fc)  or matchesCandidate_a1c114b4b21e(fc)  or matchesCandidate_a29d2113d7fc(fc)  or matchesCandidate_a2cf8aec9115(fc)  or matchesCandidate_a2d871dc0c06(fc)  or matchesCandidate_a362ce01b769(fc)  or matchesCandidate_a379dcef374b(fc)  or matchesCandidate_a3b2375fd9d1(fc)  or matchesCandidate_a3c6519ba16f(fc)  or matchesCandidate_a3d1ff69c5d6(fc)  or matchesCandidate_a48877416a4f(fc)  or matchesCandidate_a499dcd7a9a4(fc)  or matchesCandidate_a4fcfcae1221(fc)  or matchesCandidate_a630d6adc4da(fc)  or matchesCandidate_a64f4f7418b7(fc)  or matchesCandidate_a6abbeb04de7(fc)  or matchesCandidate_a6da256abe8f(fc)  or matchesCandidate_a7d80d109d2a(fc)  or matchesCandidate_a805c15f95af(fc)  or matchesCandidate_a92e716e82a9(fc)  or matchesCandidate_a93ff8aeb00a(fc)  or matchesCandidate_a965ca3aa6bf(fc)  or matchesCandidate_a9ba4991a7df(fc)  or matchesCandidate_aa4d76c9dbcf(fc)  or matchesCandidate_aa8e289e7e5e(fc)  or matchesCandidate_ab1e13c2a970(fc)  or matchesCandidate_ab901c3349b0(fc)  or matchesCandidate_abb45a0f6c82(fc)  or matchesCandidate_aca8c9d9a698(fc)  or matchesCandidate_acc3b65632d0(fc)  or matchesCandidate_add1beafd1f4(fc)  or matchesCandidate_ade1055382a3(fc)  or matchesCandidate_aef38647b9bd(fc)  or matchesCandidate_af42aa89da4b(fc)  or matchesCandidate_af4a458aa29a(fc)  or matchesCandidate_b127f482b757(fc)  or matchesCandidate_b1436d91ead3(fc)  or matchesCandidate_b29bc67604de(fc)  or matchesCandidate_b2d5644887d0(fc)  or matchesCandidate_b2e1f2f6b52e(fc)  or matchesCandidate_b2f69102c19e(fc)  or matchesCandidate_b3af4d49a1bb(fc)  or matchesCandidate_b3f7ed848bb5(fc)  or matchesCandidate_b4745116c076(fc)  or matchesCandidate_b4a2c2cf421c(fc)  or matchesCandidate_b4df0dfb058e(fc)  or matchesCandidate_b54d239f8758(fc)  or matchesCandidate_b597561725cd(fc)  or matchesCandidate_b5c4923f987c(fc)  or matchesCandidate_b7a4905740e7(fc)  or matchesCandidate_b7aa9f03fc6b(fc)  or matchesCandidate_b7e8e94ac02a(fc)  or matchesCandidate_b7fcca796930(fc)  or matchesCandidate_b82421c0cc54(fc)  or matchesCandidate_b919c7348e51(fc)  or matchesCandidate_b9903ca70f8d(fc)  or matchesCandidate_bba04282e958(fc)  or matchesCandidate_bbb03957529d(fc)  or matchesCandidate_bbbca98a0469(fc)  or matchesCandidate_bc1f969ac2d6(fc)  or matchesCandidate_bc6cf6403893(fc)  or matchesCandidate_bc82ffc00442(fc)  or matchesCandidate_be37d7685afe(fc)  or matchesCandidate_bf0f1f9cd09e(fc)  or matchesCandidate_bf1b6d06332e(fc)  or matchesCandidate_bfbb5c92e279(fc)  or matchesCandidate_c1b2521872f6(fc)  or matchesCandidate_c1b3f060258d(fc)  or matchesCandidate_c38f3c3c94c7(fc)  or matchesCandidate_c3d028769d9e(fc)  or matchesCandidate_c409464d507b(fc)  or matchesCandidate_c434aea87198(fc)  or matchesCandidate_c4554e2d29c1(fc)  or matchesCandidate_c4e12457f9ad(fc)  or matchesCandidate_c52091d466b7(fc)  or matchesCandidate_c55c1a9422fc(fc)  or matchesCandidate_c7e036472e03(fc)  or matchesCandidate_c806971dc9bb(fc)  or matchesCandidate_c91f3e4f4f67(fc)  or matchesCandidate_c95aeae82f64(fc)  or matchesCandidate_c9b0416b133e(fc)  or matchesCandidate_ca460a316498(fc)  or matchesCandidate_ca6ac64e4e25(fc)  or matchesCandidate_cb1b6cd188d7(fc)  or matchesCandidate_cb3adab16b73(fc)  or matchesCandidate_cb699fe926cb(fc)  or matchesCandidate_cbbba3dde70b(fc)  or matchesCandidate_cbd377493e60(fc)  or matchesCandidate_ccc626b98964(fc)  or matchesCandidate_ccdc271749b3(fc)  or matchesCandidate_cdf98ece53e1(fc)  or matchesCandidate_cf9ae457a6ea(fc)  or matchesCandidate_d093bcff7d28(fc)  or matchesCandidate_d0a1475fd9ef(fc)  or matchesCandidate_d0cdf15ead1d(fc)  or matchesCandidate_d166dfd911cf(fc)  or matchesCandidate_d1bd429a0514(fc)  or matchesCandidate_d25264ce8b55(fc)  or matchesCandidate_d2b80a2da667(fc)  or matchesCandidate_d328fb467fde(fc)  or matchesCandidate_d399935fe921(fc)  or matchesCandidate_d46fcb96b623(fc)  or matchesCandidate_d57cc9df7c28(fc)  or matchesCandidate_d5d1786d6391(fc)  or matchesCandidate_d7bf216bdf86(fc)  or matchesCandidate_d83ab7e8ac1c(fc)  or matchesCandidate_d9d277c94cca(fc)  or matchesCandidate_da5289078669(fc)  or matchesCandidate_dac5462882a0(fc)  or matchesCandidate_dae67f072d80(fc)  or matchesCandidate_db7b3366562d(fc)  or matchesCandidate_dc83302beb77(fc)  or matchesCandidate_dcf0308001ed(fc)  or matchesCandidate_dd70b89bb0a5(fc)  or matchesCandidate_de1e4ee66635(fc)  or matchesCandidate_df7583b86b27(fc)  or matchesCandidate_e01d5f6f4e41(fc)  or matchesCandidate_e06689e4b27a(fc)  or matchesCandidate_e093c645c903(fc)  or matchesCandidate_e1ac4a85fa37(fc)  or matchesCandidate_e220f37c2138(fc)  or matchesCandidate_e2bb3f4655a6(fc)  or matchesCandidate_e2c0a09c9e70(fc)  or matchesCandidate_e3013011d0de(fc)  or matchesCandidate_e36e845d0c8b(fc)  or matchesCandidate_e3d0d602b7d9(fc)  or matchesCandidate_e4216962d2cf(fc)  or matchesCandidate_e43b32be264d(fc)  or matchesCandidate_e446330d855d(fc)  or matchesCandidate_e6e5f137a710(fc)  or matchesCandidate_e7841fb58457(fc)  or matchesCandidate_e7c4f8095080(fc)  or matchesCandidate_e8ee47848270(fc)  or matchesCandidate_e9791820de2a(fc)  or matchesCandidate_e9ecab692c11(fc)  or matchesCandidate_ea08c07f65f6(fc)  or matchesCandidate_eabb5026e034(fc)  or matchesCandidate_ec72973956b6(fc)  or matchesCandidate_eca072fd401d(fc)  or matchesCandidate_eca43506ecfa(fc)  or matchesCandidate_ed62a8c0d9cb(fc)  or matchesCandidate_eeb9143fe84c(fc)  or matchesCandidate_eec0d899a8a1(fc)  or matchesCandidate_eeddd0d30834(fc)  or matchesCandidate_f05eb1b6a910(fc)  or matchesCandidate_f0e5006a913c(fc)  or matchesCandidate_f0e5f5f37ce4(fc)  or matchesCandidate_f1090778e3ab(fc)  or matchesCandidate_f20731eb37e4(fc)  or matchesCandidate_f3dc8fe4afba(fc)  or matchesCandidate_f4b6e9bf40ae(fc)  or matchesCandidate_f52bb6e41828(fc)  or matchesCandidate_f5b6d98855d3(fc)  or matchesCandidate_f5ee058f41e8(fc)  or matchesCandidate_f64aa341c75c(fc)  or matchesCandidate_f684e6709474(fc)  or matchesCandidate_f6cf5b77e43e(fc)  or matchesCandidate_f6d8696a52a3(fc)  or matchesCandidate_f7ae34db028c(fc)  or matchesCandidate_f7bb3f1b0068(fc)  or matchesCandidate_f7c5607e34c2(fc)  or matchesCandidate_f8881bffb6b0(fc)  or matchesCandidate_f895701a49ae(fc)  or matchesCandidate_f906ab5abc7d(fc)  or matchesCandidate_fb37b6bce038(fc)  or matchesCandidate_fcd0ce0def18(fc)  or matchesCandidate_fcf9f880515b(fc)  or matchesCandidate_fd0fd381cc3b(fc)  or matchesCandidate_fd190548c214(fc)  or matchesCandidate_fd9f2b298cff(fc)  or matchesCandidate_feaf7e3d2654(fc)  or matchesCandidate_ff547eedc55e(fc)  or matchesCandidate_ffc6922b73a2(fc)  or matchesCandidate_ffc8141be6ec(fc)
}

predicate isSiblingSinkCall(FunctionCall fc) {
  matchesCandidate_0013186bcff3(fc)  or matchesCandidate_05285f178fe4(fc)  or matchesCandidate_0531a4389956(fc)  or matchesCandidate_0659c99e248f(fc)  or matchesCandidate_06a0eb78daf8(fc)  or matchesCandidate_0cc40ea5de45(fc)  or matchesCandidate_0ce04455d17d(fc)  or matchesCandidate_0e2093592d13(fc)  or matchesCandidate_1287e4488cf3(fc)  or matchesCandidate_135b6cc3f507(fc)  or matchesCandidate_135bee680ae6(fc)  or matchesCandidate_14380a54d58d(fc)  or matchesCandidate_161b0a702322(fc)  or matchesCandidate_1addcfde2aa8(fc)  or matchesCandidate_1e56b266f491(fc)  or matchesCandidate_1faef3294a96(fc)  or matchesCandidate_202b3fecec2e(fc)  or matchesCandidate_203cfae53f79(fc)  or matchesCandidate_21bff992e0ae(fc)  or matchesCandidate_21f735bd8bac(fc)  or matchesCandidate_22967851474f(fc)  or matchesCandidate_22e1065d3b6e(fc)  or matchesCandidate_232883dc12fa(fc)  or matchesCandidate_236a10d3f221(fc)  or matchesCandidate_264e615e7202(fc)  or matchesCandidate_26f01291bb39(fc)  or matchesCandidate_28cbc0a668be(fc)  or matchesCandidate_2dac1e28d7e4(fc)  or matchesCandidate_2fe8be4f46d6(fc)  or matchesCandidate_322698f977a5(fc)  or matchesCandidate_3229767a078c(fc)  or matchesCandidate_334ec9c1647f(fc)  or matchesCandidate_3beaca8e9efa(fc)  or matchesCandidate_3d0a91b6504a(fc)  or matchesCandidate_3d79c89d3c69(fc)  or matchesCandidate_3fb467b9a303(fc)  or matchesCandidate_4068feb0b58a(fc)  or matchesCandidate_4287968f551c(fc)  or matchesCandidate_431a34e00fa7(fc)  or matchesCandidate_4621f5d4da67(fc)  or matchesCandidate_48fd2c4d734d(fc)  or matchesCandidate_496f37cacf39(fc)  or matchesCandidate_49741afa9ef7(fc)  or matchesCandidate_49ac46fd68ac(fc)  or matchesCandidate_4a30b20595c9(fc)  or matchesCandidate_4b4e85d5da41(fc)  or matchesCandidate_4c58ddf182b8(fc)  or matchesCandidate_4dbc01e40957(fc)  or matchesCandidate_4e889ed6e463(fc)  or matchesCandidate_4f07a9044546(fc)  or matchesCandidate_51cbc27401a6(fc)  or matchesCandidate_526b03cfe547(fc)  or matchesCandidate_52a465efa123(fc)  or matchesCandidate_53d4fb6830b9(fc)  or matchesCandidate_554a89f34c50(fc)  or matchesCandidate_59dca292cc18(fc)  or matchesCandidate_5e4f5bc0d3ae(fc)  or matchesCandidate_5e59d51183d9(fc)  or matchesCandidate_614596eb4697(fc)  or matchesCandidate_61741606ad34(fc)  or matchesCandidate_61cf099052a2(fc)  or matchesCandidate_65217fa68ed5(fc)  or matchesCandidate_65f5b07c2f80(fc)  or matchesCandidate_67d9dcbe6c2b(fc)  or matchesCandidate_6b35471b882a(fc)  or matchesCandidate_6b658f866c04(fc)  or matchesCandidate_6c3e4e769ce7(fc)  or matchesCandidate_6cbb73e2216a(fc)  or matchesCandidate_6efe2df3af6e(fc)  or matchesCandidate_70bda12e4b2c(fc)  or matchesCandidate_719b0b5b8507(fc)  or matchesCandidate_730245b531c7(fc)  or matchesCandidate_74a336629bd3(fc)  or matchesCandidate_74ac34955f0c(fc)  or matchesCandidate_76004f4a20cc(fc)  or matchesCandidate_76611dff5871(fc)  or matchesCandidate_76a7e3ec50be(fc)  or matchesCandidate_78a0ddd3c16a(fc)  or matchesCandidate_7a96b7d1d4cd(fc)  or matchesCandidate_7aaf765ee00c(fc)  or matchesCandidate_7af09344b9d8(fc)  or matchesCandidate_7afc13f3bb10(fc)  or matchesCandidate_839da668f685(fc)  or matchesCandidate_844124ef1acf(fc)  or matchesCandidate_84549280437a(fc)  or matchesCandidate_8664e82db021(fc)  or matchesCandidate_88b8226d1e82(fc)  or matchesCandidate_8ac157df70f4(fc)  or matchesCandidate_8c5b2286ad14(fc)  or matchesCandidate_8fa3653ed148(fc)  or matchesCandidate_94c807a62c30(fc)  or matchesCandidate_96af8b53a30b(fc)  or matchesCandidate_99e191fe18a1(fc)  or matchesCandidate_9a3fc40ab42b(fc)  or matchesCandidate_9adbffea2c94(fc)  or matchesCandidate_9d72a3c1e077(fc)  or matchesCandidate_9d8455ae8ff5(fc)  or matchesCandidate_9fccf4b3a526(fc)  or matchesCandidate_a068c25e2e69(fc)  or matchesCandidate_a299fe8afc57(fc)  or matchesCandidate_a31c3a346bc5(fc)  or matchesCandidate_a5943f50f3fa(fc)  or matchesCandidate_a5cbea6e4206(fc)  or matchesCandidate_a6cef013bc46(fc)  or matchesCandidate_a819ac1044cf(fc)  or matchesCandidate_a8632d4b82a5(fc)  or matchesCandidate_a8b198112a6f(fc)  or matchesCandidate_ac294672ffe1(fc)  or matchesCandidate_ae65d20579fa(fc)  or matchesCandidate_ae86a8e3ffef(fc)  or matchesCandidate_af51dee088a3(fc)  or matchesCandidate_b0ab1ffd1f2c(fc)  or matchesCandidate_b1143055ff8c(fc)  or matchesCandidate_b70f6b543836(fc)  or matchesCandidate_b8fccbb13f69(fc)  or matchesCandidate_b9e9e2af7064(fc)  or matchesCandidate_bbe0a2518472(fc)  or matchesCandidate_beac50b20be9(fc)  or matchesCandidate_beb01cdc0132(fc)  or matchesCandidate_bf1eaf83eac0(fc)  or matchesCandidate_bfd53100bc0a(fc)  or matchesCandidate_c06875fc7ebe(fc)  or matchesCandidate_c0ed8013c5d6(fc)  or matchesCandidate_c6308d384ce7(fc)  or matchesCandidate_c9a9c9334ebc(fc)  or matchesCandidate_c9fb7ec56215(fc)  or matchesCandidate_caad23b48e29(fc)  or matchesCandidate_ce40015793fb(fc)  or matchesCandidate_d327e6165146(fc)  or matchesCandidate_d374e8e164b9(fc)  or matchesCandidate_d38be7d98b2f(fc)  or matchesCandidate_d4ad6cb7ce74(fc)  or matchesCandidate_d541cd0558cb(fc)  or matchesCandidate_d5841f23d3fb(fc)  or matchesCandidate_d84d5ba6b155(fc)  or matchesCandidate_db37c2890276(fc)  or matchesCandidate_dc6d48128ba1(fc)  or matchesCandidate_dd4680285b42(fc)  or matchesCandidate_dd8f3a6a163f(fc)  or matchesCandidate_ddc95d290c50(fc)  or matchesCandidate_df3f69c50b25(fc)  or matchesCandidate_e447d3e5e989(fc)  or matchesCandidate_e45b3e3bc068(fc)  or matchesCandidate_e55da18084d1(fc)  or matchesCandidate_e568992eddaa(fc)  or matchesCandidate_e75eea6a70ec(fc)  or matchesCandidate_ea682a4bb962(fc)  or matchesCandidate_ed542e34e261(fc)  or matchesCandidate_edad843c5173(fc)  or matchesCandidate_ee8ca0eb30e9(fc)  or matchesCandidate_efa221e784be(fc)  or matchesCandidate_f237d39b0666(fc)  or matchesCandidate_f26b04c610f5(fc)  or matchesCandidate_f480d0683eb2(fc)  or matchesCandidate_f66f6f6de789(fc)  or matchesCandidate_f6d481651905(fc)  or matchesCandidate_f99434e839ab(fc)  or matchesCandidate_f9b2091ebe07(fc)  or matchesCandidate_fa1bf5f43c88(fc)  or matchesCandidate_fad810e3360e(fc)  or matchesCandidate_fb89aef63d0d(fc)  or matchesCandidate_fe4b1b525fc2(fc)
}

predicate siblingDiscoveryRecord(FunctionCall fc, string candidateKey, string candidateRole, string shapeId, string reasonCode) {
  matchesCandidate_0013186bcff3(fc) and candidateKey = "0013186bcff36cda849a2c73f69555b5061c0bdcc90e69f5754012ca0dc10dd5" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_00304ed58fdb(fc) and candidateKey = "00304ed58fdb9e925d63ff33a781be7e275060006b1f20e60d9be4cab3d3305a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0076e5144ed5(fc) and candidateKey = "0076e5144ed5cad95e0c887b4de1b2a0095154d289a35f1eb27b2cf88b9a6958" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_00de77fa6722(fc) and candidateKey = "00de77fa6722108e7fe82e4e21ac5159f766fa1912d0a2a438272b3e8c44f4e1" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0194a1272fb3(fc) and candidateKey = "0194a1272fb34578db13a730ad4be27ffd7d1ec0b0319006baee439508edf92d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_01ae50eae8d7(fc) and candidateKey = "01ae50eae8d73ba87657b8ee71af569cdae47402e3c94fcdf7b8f9b919379abe" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_020313e4674e(fc) and candidateKey = "020313e4674e7d97d8482de9e25777fb9c02fe9426fca60c2c733895bf4a645a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_024639b49991(fc) and candidateKey = "024639b4999128efa0458a391a22b7fc64b924d5e3c0d7e9d3be363ee299cbc3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_034cf0ff5a9c(fc) and candidateKey = "034cf0ff5a9c14f3cc91065627393869b4b7a768c2bb1ae4f1902efb0996aa71" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0526319eabc7(fc) and candidateKey = "0526319eabc71abda371d368619789abb7f63c186befe73106bff6f4d9de1edf" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_05285f178fe4(fc) and candidateKey = "05285f178fe490301a2b4af8314f0750a705e17bc7ac53e01d4f1b8de20300fa" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_0531a4389956(fc) and candidateKey = "0531a43899562537c6bfaf9d95be6e6fe1025202a19cae9aabfe9965a17019e5" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_053c96ab6292(fc) and candidateKey = "053c96ab629249573e0399a10a9f6d5e7573de7b5c14f09b5ab8a709838d5a44" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_061c72724d04(fc) and candidateKey = "061c72724d047993a01f4c866a0bb20786d2f742b56cf58d7c52c6d357ad85d0" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0654f458a711(fc) and candidateKey = "0654f458a71177ec39fa987f6d6059606351fd96ebd94233d11cb9867375e3f5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0659c99e248f(fc) and candidateKey = "0659c99e248ff80f4a83a5e5ec5945313471b3349e7164d8af2d39d2a92a9f4d" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_069e169556b3(fc) and candidateKey = "069e169556b35c5bc024c8d29453617e1722f6eaed88ae7d0191581db80688f5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_06a0eb78daf8(fc) and candidateKey = "06a0eb78daf808f0b1fdef5f9a2f1f242215263321a53d5383b60258eb26c3d1" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_071d07753e20(fc) and candidateKey = "071d07753e203368480d9cb50e7da9cffaca044d8a2c4b21be403c3edb9af642" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_07223bf92cbe(fc) and candidateKey = "07223bf92cbe6aee679d74bc868f8b0dc80184481dacd4d6c9f1666339a10fb3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_073a9136b3f7(fc) and candidateKey = "073a9136b3f7dbd4f4b3d9b814b104dc509bb32f6920d99df21ba5fbbe3f8bf0" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0767d2205a06(fc) and candidateKey = "0767d2205a06e54c2640a9d868e95aff0d10ee90526a3239f4701940f7f81868" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_07c6c4e24d04(fc) and candidateKey = "07c6c4e24d04dc21606be92c67e45618504ba5e3e4e59e78630230e65763a520" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0835e291e0ba(fc) and candidateKey = "0835e291e0ba48ff3774840f6f7ef15f08ab817b594ec1f3860878631960caee" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_08d0031422aa(fc) and candidateKey = "08d0031422aa9bc16fc5e3fbb0b911f6a7fc6e9092fa4ac57c97ea757ba8f2c0" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0a6a78ef0e21(fc) and candidateKey = "0a6a78ef0e21d956c22413bbfc2d2c0c9611c96b3ad8c43040aac93047a036ab" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0aa8abf4a07b(fc) and candidateKey = "0aa8abf4a07b67b7fa49bd3020d12a1c8d9e947e5aaaf2150b40889a003db371" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0b2a9d7ef1ab(fc) and candidateKey = "0b2a9d7ef1ab8ca55f0545a37ea6f9d9875fe7424a665386ab62febdee869026" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0b425d1a46fc(fc) and candidateKey = "0b425d1a46fc0919e6b7b7ea5ec8746711b5c2a1cc385d3d1c94c2f145022165" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0c27728f18ee(fc) and candidateKey = "0c27728f18eea98c5b6c1a89ad0962fe6d1f61f2740167b29811d5fa69320451" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0cc40ea5de45(fc) and candidateKey = "0cc40ea5de45c4f0e92b8f2f4ff07c9f8f9f97708b5328e2a0b98361c65fd18e" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_0ce04455d17d(fc) and candidateKey = "0ce04455d17d71526f216c1f90355e41fb9f5e951038a5ef21baaf4e0ff36a8d" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_0cfaac296842(fc) and candidateKey = "0cfaac296842ff547f4923a16ec3d30390e88576de4425eec3e3b22728fd3794" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0e2093592d13(fc) and candidateKey = "0e2093592d13932fffaed2f942e5a8930165a44f42a8fe92690ef97c2083a072" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_0ee1dd8d7a34(fc) and candidateKey = "0ee1dd8d7a34968283545bbb641259d8956f6a97726aebdfbf4c135269320ae8" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_0f14af56baa6(fc) and candidateKey = "0f14af56baa62128bd04c74de2cb2883428f630ad9f86f47f5a5aa63fbf00e28" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1117cb4b4fb3(fc) and candidateKey = "1117cb4b4fb34ecd7fcb6053cbdca57febdc6a22ec9cbcc06903144907296d29" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_116c840033d6(fc) and candidateKey = "116c840033d62589754cfe3bf5f5f21855a1718824b9eb4f321e84e8c46a554c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_11b1d1f0fe7e(fc) and candidateKey = "11b1d1f0fe7e6c0e47c23ea8f98f377ac7bf40880aead6d4e853965b6fcf97ad" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_11f6ba3256e1(fc) and candidateKey = "11f6ba3256e16831f08ad8f07468474540df4b18eddaa0276dc77380a6b7162d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1287e4488cf3(fc) and candidateKey = "1287e4488cf35cf13e443f78716a697a28041955c1b20399432924cae7ee3f19" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_135b6cc3f507(fc) and candidateKey = "135b6cc3f507b12b4386e583b9df42e5e81c3e894d401bd2de4ca975b25d4646" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_135bee680ae6(fc) and candidateKey = "135bee680ae6d1517a207392749c2908a80712486119f78b14f2b2d9a2017017" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_142eb05e2943(fc) and candidateKey = "142eb05e2943360c07a84151b3e251b0efc4477eac0696a41fe76241dd6ae771" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_14380a54d58d(fc) and candidateKey = "14380a54d58dfee5bf8aae8d10ace7b7211bcb169025384b650010a6b7cf6fa2" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_147a36cb8694(fc) and candidateKey = "147a36cb8694c8da70c4d71e4eda1e5cc74264cf7ac07a27a9f6fc7945f1002e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_157030d0f78c(fc) and candidateKey = "157030d0f78c5cbb52ed66e760b94cd853545c705767f9420d20f6ae47c1cd0f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_159c6159cc1b(fc) and candidateKey = "159c6159cc1b2094d71ccb29cdfd63372b94d4e6fb3d62b0b6e8c4595058a373" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_161b0a702322(fc) and candidateKey = "161b0a7023224a6f4c0b2994bf4ba3c0ba235b1b7112ed7a288368e72bf65d04" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_162482ecad8d(fc) and candidateKey = "162482ecad8d76211736989480b0db8ef40c54e6d27d1b8bc229eef0ce3cfeea" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_168f4df704ed(fc) and candidateKey = "168f4df704ed1b2f918f217e795e5bdc3f1f5b3fa570bd75dcd84b7c5e51c24e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1770dc22d0ab(fc) and candidateKey = "1770dc22d0abbdeb0eabbd2e00e6b81e40775fdcf206ab55e56a478358675e07" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_17eeb281e587(fc) and candidateKey = "17eeb281e587291501cf8568d809707c3aec5b5e2c4258be22275b29c9b034b4" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_17fd60d7bb07(fc) and candidateKey = "17fd60d7bb0782383e2d0efbd543f68b35ac1e950b959ce0c7b3109562d0f374" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_180c8835683a(fc) and candidateKey = "180c8835683af8b480a6825f33b04e9fc27beee11aec26faec6a04c0de334f99" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_182e054ce792(fc) and candidateKey = "182e054ce7927dcc4767be1fa301183ffb4c0b656c6ac1b751493b7359d7acd5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_18431986fca5(fc) and candidateKey = "18431986fca58aed8364e8818f583234cee923c9e427c9a664671f529a34b9d3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_18b6e934cc47(fc) and candidateKey = "18b6e934cc4783787cf259aeee5857064ac6a01e66f5ea46b84ffd7a60494fe4" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_18bcb3a26aec(fc) and candidateKey = "18bcb3a26aec1299aea13ca7622f914e15dce3ccc3c110b8f7d13431b9a575fd" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_19b15b86a3ea(fc) and candidateKey = "19b15b86a3ea619726a4b165d89c261b069340c93a92933ede44e4fb55a6a699" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_19fecbc3c27f(fc) and candidateKey = "19fecbc3c27f5bd32b5a5d07b834108b67bf2e8da1b6aa7d7302a9ea110d6594" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_19fff280fa41(fc) and candidateKey = "19fff280fa41535c62e035e39cdf99ff38d63993bf87addc591a62bae0f95982" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1a5ccbac27a0(fc) and candidateKey = "1a5ccbac27a0be2adc53c53844619b55aac7473cadf2294260e4cb6a296d0aff" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1addcfde2aa8(fc) and candidateKey = "1addcfde2aa87c48e1dc029cd5966c92741426825492e8ff141c4d30abdae7f4" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_1b289d1f6ccc(fc) and candidateKey = "1b289d1f6cccaa36586219276b8b69926457cd9383331271a4ec661d39fb29ee" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1b52b8c6d6dc(fc) and candidateKey = "1b52b8c6d6dccb861ca9d4b2047b9793d497ae47814adf8bbde0b3f97b7a73d4" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1be55d705aca(fc) and candidateKey = "1be55d705aca916e492e93291db13b53c015f1a9ec04fd0dad2e302fba35e2f3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1c1452e0ee82(fc) and candidateKey = "1c1452e0ee820ff31750ec5144ceb0e8b6d3e4ed0aa30c80532184c85a3b81b9" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1c6098559c57(fc) and candidateKey = "1c6098559c57ed397d10ef5f15000a55119798dae807c7ba2496d55e35caecca" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1cd324c8cbc8(fc) and candidateKey = "1cd324c8cbc8469169a6127fba6663c5fb057809eff7edd971a1d71ec3197338" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1d07423a5dee(fc) and candidateKey = "1d07423a5deed9e0272f3f303fbba4b0596af8cf1ca291fec0f62aac2b6cce7c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1e56b266f491(fc) and candidateKey = "1e56b266f491b058c5f16cd039eba02010794328c0c1d12e55e110a1ed0577b7" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_1e6e7a8fce23(fc) and candidateKey = "1e6e7a8fce23f7dcd404035582c94f6ab79612adeb563671d60347a14431dfd2" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_1faef3294a96(fc) and candidateKey = "1faef3294a969f7f844240db548b086173840d5afacbf8ae3b233757c2f540bb" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_202b3fecec2e(fc) and candidateKey = "202b3fecec2e1b17ab0d94da87a6e9f29e23af5e1cae2ca80f83b444533e8a88" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_203cfae53f79(fc) and candidateKey = "203cfae53f79c96001b32622046ff8d6cfe3055fc60e2074a69c1ccff58d162c" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_2056cc6c5d44(fc) and candidateKey = "2056cc6c5d4415b96a27629e8fc9b042d2684deae14313ad3324d0379c587347" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_20d4da449b82(fc) and candidateKey = "20d4da449b82be186dce28f1742247f3a4dc7e5c131fbcbc1f2db2e99bf0808d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_21bff992e0ae(fc) and candidateKey = "21bff992e0aefbb73ad9b35b66d144f76df90922e4dbc7ae1449e61ec6223568" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_21f735bd8bac(fc) and candidateKey = "21f735bd8bac51bab25bdade4808c4343b2eb2e9a014e9c707a8aee9241fd741" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_2222993dcd51(fc) and candidateKey = "2222993dcd511c4ce5008fa3054266c83fb0282d74470abd63f36c0e7d2e9d11" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_227655739a60(fc) and candidateKey = "227655739a601ac87739bd8cd7e90fa4cc0f20d51c4e3723919671eff0d6de04" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_22967851474f(fc) and candidateKey = "22967851474f072585691677794da23716f63310e8649ac741e7b2be476ff6d2" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_22ae96f23f22(fc) and candidateKey = "22ae96f23f226124814697bb040cfbb884def8a7a881e1b6407767d74ac3b697" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_22e1065d3b6e(fc) and candidateKey = "22e1065d3b6edc7dbf552607d3a03779959ce510dc49f4c1b25f11b18a9399d8" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_232883dc12fa(fc) and candidateKey = "232883dc12fa43244b3c26f7286891a0659b147c2a7983bf2ca06eeb18fe4df4" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_236a10d3f221(fc) and candidateKey = "236a10d3f22192a66679b7bb7483a07068c9134be5ac2ccb7b05db88129b3c75" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_23ce5ae74d34(fc) and candidateKey = "23ce5ae74d340a9ab95af762e657a1da911704ea04bbf0c779c188376a23b33e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2426f6f40d2b(fc) and candidateKey = "2426f6f40d2b5b462002f39974b4b37cbf24396cb477dddcfe3b766bb30b9fce" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2464d6dad3b9(fc) and candidateKey = "2464d6dad3b91b23490c0b2299a410b901990fdfeac19a2e9a7454f5505180be" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_24ff8d212219(fc) and candidateKey = "24ff8d212219a8b55a4ad8d7d173171c74832cfe52403ae4bf34b0f5fbee0b64" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_264e615e7202(fc) and candidateKey = "264e615e7202f5b7ab80e2c89424dac7c0f3525a5566db180843054b0823819f" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_26f01291bb39(fc) and candidateKey = "26f01291bb3969b4e8f4a039b11ada699d5cf5ff7bd5a9e194279f0643ee9946" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_26f0aeac8b4d(fc) and candidateKey = "26f0aeac8b4da1ffbc98ba60d0ea9acd54e6c3c359d2a42742875aada7838e2e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2717c0b7309a(fc) and candidateKey = "2717c0b7309a2298df3875c72441a1290f9af9538702263dc76882d817c81cef" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_27dcc84beeac(fc) and candidateKey = "27dcc84beeac096d3e0265af1008f3ba84ae50666219f949b8c517e213b8378d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2827e967edec(fc) and candidateKey = "2827e967edec41bc417bd9ea2d973e878899b5ad44b3bbd9f987ed18cbcbf880" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_28739086c942(fc) and candidateKey = "28739086c94277a3dc5a1d3159696946e42864e4fd102f7631ecfc300739edab" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_28cbc0a668be(fc) and candidateKey = "28cbc0a668bee80c3be331bc8533b86d3203bf7d20239eb9b445d5e0561b0752" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_29584b6178c1(fc) and candidateKey = "29584b6178c1174dc60cc0cc401898db7a97a08cd98742cebc7b7dc22c607f5b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2993ce07f128(fc) and candidateKey = "2993ce07f128c98594c3dcc8db3620f2ef63166a9af91dff3497e2756ac78c56" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_29cc0cf0325c(fc) and candidateKey = "29cc0cf0325c73de4a605edd111f3a74872fa5afe3f1afcc724b08cb92f9c8d2" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2a1c5695f270(fc) and candidateKey = "2a1c5695f270fbc304c7857e171bfb8cb75d19435d013a249029461a6c2763b5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2adfbd42f429(fc) and candidateKey = "2adfbd42f429ac38d6b6a376ac08bb7abe19ebc4be7556d51d9593d9271254cc" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2b21b6172675(fc) and candidateKey = "2b21b6172675c927797fc31c36b61506c1639c7fd16df6c87ba1d422bfe4c52b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2b73720bf760(fc) and candidateKey = "2b73720bf760884f2fb3bd86f6f192c69dbbdd859a08dc8e14df2dd28085eb04" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2c97cd1609c6(fc) and candidateKey = "2c97cd1609c63d44f2bf7d97aa9ca6949a88abc03ea90948fdf2e86397f7759c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2d1327dc608f(fc) and candidateKey = "2d1327dc608f56199e1c2a1b47cee980a26d49eb013e4721731c09175932b151" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2d249f0732d6(fc) and candidateKey = "2d249f0732d6492f39b44187f5ae08eae9a1b1c4b0029dc8329789a334a91d59" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2d25153b947c(fc) and candidateKey = "2d25153b947c68d7ba97106307f17ba3925bfe671984851538bc15c53944f093" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2d666d8bcf2d(fc) and candidateKey = "2d666d8bcf2d2ec2db447437a0cf32e7233be674ec319ca1aff5047b6f185c8e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2dac1e28d7e4(fc) and candidateKey = "2dac1e28d7e4ac469d415e4beebd192d3fc58cf612e92a60dd1edd5ed84fef9c" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_2dcf06b3ad2f(fc) and candidateKey = "2dcf06b3ad2fdadb52f21aed4792793459dbdf278a8a28c7055ff8601326d668" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2dfd199f3af6(fc) and candidateKey = "2dfd199f3af64f2cc377e2d214305522bcdbca37b2f43d442478113455881c37" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2f8a307de2d4(fc) and candidateKey = "2f8a307de2d4b747946cf2ec35dccb41f506f40ee1d1920a2ec5e35486084882" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_2fe8be4f46d6(fc) and candidateKey = "2fe8be4f46d647bd6829e57e6e794ae962d3679af7bebc169cee468c6ef41db8" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_306b80b1a9f7(fc) and candidateKey = "306b80b1a9f7d25f32bc6934154b7abdd4b37d9b0845a233052a1eec4f6ba7ae" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_3084942673d0(fc) and candidateKey = "3084942673d09f1277e31e7f70ec48b79f2f08ac653eac8c5d65ed0ed7e38f92" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_3138da31742b(fc) and candidateKey = "3138da31742b4f74b2f3f507ce62c6f7efc020ad1f3af645f7a5d1856df5cef8" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_31411e8e78ac(fc) and candidateKey = "31411e8e78acf321bc6850cf3792ce957e30c5be810cb92ccacfc59e23120d9f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_319a2278047e(fc) and candidateKey = "319a2278047e1a1e6dad66835962dc6017e6d8a2bf7b1b20821b2af7c6c72196" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_31f3450d527c(fc) and candidateKey = "31f3450d527c27f1dd200cc8968ef16027346e67da62a032902c98e64720b595" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_322698f977a5(fc) and candidateKey = "322698f977a59c58ca991bd599261f4eb6bd2ae4030328a3220a6d423ed46505" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_3229767a078c(fc) and candidateKey = "3229767a078c9188753ff935d4d58b578e448cc2dc63c7ffa05ec99c01abf42b" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_32851cc1afe0(fc) and candidateKey = "32851cc1afe09bf2a6c188209be1b0cfd0b40a4e4e1e2186b3dd05907413a815" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_32c9688b5bd0(fc) and candidateKey = "32c9688b5bd04132be3c97dc5cb28b7b1434d42e0db870b0e1b2e89d390c76ab" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_3343500e4b22(fc) and candidateKey = "3343500e4b22f15134adb7d70bbb475df177cf640316249d21c1ece2afdbf20b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_334ec9c1647f(fc) and candidateKey = "334ec9c1647f26d6d0098c02ee9a92ab5245cdaece93af55d105c2caf372b1b1" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_33b642da1431(fc) and candidateKey = "33b642da143196ac91962ebd47b5c62f300b65c05511e5d3e6b6d59bb64a6e13" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_33d016621a0d(fc) and candidateKey = "33d016621a0df2652da0e26fc690b865b96679f3d5e465c6277fbf012e1bc15f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_34997a34da26(fc) and candidateKey = "34997a34da26efdc36b680d217eb36e1301a54f898cc76ce9360470d8ab4f724" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_349d785ed7b0(fc) and candidateKey = "349d785ed7b012446d6b087329d624e98437755059973c6ed47dbce3b7648394" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_34abea79631f(fc) and candidateKey = "34abea79631fbec56d179a322ab37bf99a4eb965c0f630544e5d90f516796f60" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_34e7d807e131(fc) and candidateKey = "34e7d807e131355167616e5fa7a54bda2a1b8b150ba35a1e69dc2cbd230df7f6" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_34f52d29b3a4(fc) and candidateKey = "34f52d29b3a4bdd99af6e48eab96a64721e6842d864ebd9f21ec200e26f8ff18" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_351b8cd26e54(fc) and candidateKey = "351b8cd26e5483047934ce9b913fce59333e520b7bb120a40f9942f4132df55c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_35aff470cb60(fc) and candidateKey = "35aff470cb60e9491594016017760ad754f6712e95121aa533233ef24ef96668" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_37150959a28b(fc) and candidateKey = "37150959a28b11c0e0d7ba715d0f88765f2ff57cf274ccd5aab9f9ee251fb335" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_38ade75db23d(fc) and candidateKey = "38ade75db23da967c1c256044dd86c4bbf373bf3fec03878708b8875726ece66" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_39e04ed2889b(fc) and candidateKey = "39e04ed2889bb5d6db42356f28d68939e66f20d1596eef7826351c091dbb5d00" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_3abc349867d5(fc) and candidateKey = "3abc349867d57c25629d98bc68c96c4a38f889b4fc6f7e83354fcd91c0ab7121" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_3beaca8e9efa(fc) and candidateKey = "3beaca8e9efac841675da102dd3593018dc9a9b34f5be0dd216873e215e1b7b3" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_3c4c3e7d860a(fc) and candidateKey = "3c4c3e7d860ad16f55ed6051aeeb1b6c80567341cd6d01f7f913e297386b3379" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_3d0a91b6504a(fc) and candidateKey = "3d0a91b6504a09cf272d41ada237004c14be06fe6b8087f8bc75d3df1ae9acd5" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_3d79c89d3c69(fc) and candidateKey = "3d79c89d3c69ad4273aea6b99392f6b7d670d6144d77b540c675b7d73b8f9368" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_3d99937ea796(fc) and candidateKey = "3d99937ea79648d64cbbb18e70ec35160ee8e683d830a31d48638e0726418190" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_3e9b31b22f30(fc) and candidateKey = "3e9b31b22f3056cb42a9c4cde8a2c2742b35c54135170352016be8f2eaa73464" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_3f05ecd2a3eb(fc) and candidateKey = "3f05ecd2a3eb3e64c711846e65cfcb87b5502fceb5d8b7249298643d18222fc3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_3f6967e87bd4(fc) and candidateKey = "3f6967e87bd489db4c07051fac9a6396becfce16a47a9602be71a7e6ea416876" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_3fb467b9a303(fc) and candidateKey = "3fb467b9a303b8a1ed24bca2cdd89db7557dedb2b2433528a892d618fcfdcf92" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_3fb4a91e21ec(fc) and candidateKey = "3fb4a91e21ec13695a22d6676920d2fab03ef7bf9f11c94c8943101ee962a05a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4068feb0b58a(fc) and candidateKey = "4068feb0b58a02e9f97dd5ffb79d952fc0a14e43ab2fd3cabcb78c6496c8a0dd" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_4080e5ffac6e(fc) and candidateKey = "4080e5ffac6e41441c3101551f4c51644c3d4119f1a50acb480cd6013b8039e7" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_40bcfaa02003(fc) and candidateKey = "40bcfaa0200372ce378e02cbaa25338b46ccca83f77b67b828994e1c20124ab1" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_40f94a13862a(fc) and candidateKey = "40f94a13862a15b8aaac414eb69542b476f51684d0dcebb46284183c0947ab81" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_415ea99aff69(fc) and candidateKey = "415ea99aff697963eb67c83b22c1b60edd04084210de3390b7625219bd8d5f40" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_426d74e29d12(fc) and candidateKey = "426d74e29d12c34d67fb3b18b7e381253bf1e8a1dcd87379e5316e817c0b5255" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4287968f551c(fc) and candidateKey = "4287968f551c0122b635fdc278a39c5d2a2f848f2ad85badd627d41ad29e0cd0" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_42b7f4476e0e(fc) and candidateKey = "42b7f4476e0eeb846186d385a2d3a6e9bb5b77164bcf0d81c9e52c13ac17fe14" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_431a34e00fa7(fc) and candidateKey = "431a34e00fa7346b7540fd9be0340c11cf5245004db756e7e5580344b456309a" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_4366a9797c4d(fc) and candidateKey = "4366a9797c4d07b3d5f959198dbc1fa4983e3e61fb6acdf19e543906710e5204" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_440b3ca61049(fc) and candidateKey = "440b3ca61049ad42cce81f868f5815dc38f258fba0d8a856fe7a14e15ecbe273" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4424bccace00(fc) and candidateKey = "4424bccace001101ceab612cae4c05cb4d1596dea7f42e976e568e842ac5a3d5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_443e507918bb(fc) and candidateKey = "443e507918bb4b9249019b5f9018aab504e1e7e8e01f31b6234304c6de540a0c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4621f5d4da67(fc) and candidateKey = "4621f5d4da67f227df7e07ef5d344fb74dd9573a3e2fb10e1e0cb66e1611b2b5" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_4673ebfee7d8(fc) and candidateKey = "4673ebfee7d8925bb37e972079729af42522c3986eeb675742de853ed61b53cd" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_46acc46c7f38(fc) and candidateKey = "46acc46c7f3888854fc9dc757cb4858ff14a74686416c0da0eea80d8a474a2e6" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_486c3d9e3e4d(fc) and candidateKey = "486c3d9e3e4d52a6b690cf20b23f5ade36a6996ad098c820b8b09ee887d93182" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_48f5bef1bcbd(fc) and candidateKey = "48f5bef1bcbd646db0221132275373df6045f9a24ee184f715f08ed68d22c42a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_48fa55537307(fc) and candidateKey = "48fa55537307c27a9ef1b16613868a366d0cc310a6d87b9830ab4dbf861a36d6" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_48fd2c4d734d(fc) and candidateKey = "48fd2c4d734decca86bc93fcee96f655e45c3a7a575719c41d11d4d056791dfa" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_493575817ed6(fc) and candidateKey = "493575817ed60b36184b118c4cf438a75fdfdcd3030a4473f59ec93a50ceb68a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_496744f5d147(fc) and candidateKey = "496744f5d147c06600589eba0ee5deaa70609b07e5d3ed4039f065e0547a9e5d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_496f37cacf39(fc) and candidateKey = "496f37cacf39c7f981019ea1fa591c494038cd396645ecd1d4f70d4f3b8bfde4" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_49741afa9ef7(fc) and candidateKey = "49741afa9ef795a6e3ee5f2b8fa55f9773c7be898987f80ae2ff2811636a5c2e" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_49ac46fd68ac(fc) and candidateKey = "49ac46fd68acd9b72372bf7c18c2479907242ccd4b13922189cd49f8fdd104ae" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_4a30b20595c9(fc) and candidateKey = "4a30b20595c95cba0db84255c63b278577f1b16f5fcaf3b0939348e024262046" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_4a96fffa2b11(fc) and candidateKey = "4a96fffa2b1128b502f5fcea26d5930242a254f3dcd306dcdc928200d5f34a72" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4ab7021c57ae(fc) and candidateKey = "4ab7021c57aea4212d34032310e2280457dff23846a162f637454194a5d519cc" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4b0f2fdb6535(fc) and candidateKey = "4b0f2fdb6535b7fb6ab88be34ffbbd1baf8591a98d2a341cff0c9ab5e786a70d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4b155afdc65b(fc) and candidateKey = "4b155afdc65b67ea8cd62e6d8dc32256bbe2fedcc22331309221ef07aca77f88" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4b4e85d5da41(fc) and candidateKey = "4b4e85d5da41577f263a10f1eaa184b6589bdbb2dead2f401c916226f138a720" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_4bb493e51f34(fc) and candidateKey = "4bb493e51f34242a2a3e79ff31dc4eab4827fbaa7253eea16e87f06d179e251b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4c248e85f246(fc) and candidateKey = "4c248e85f2464ed3f395b6c8d3d5af064fcbbeb54e53afd782eadfc102950cce" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4c58ddf182b8(fc) and candidateKey = "4c58ddf182b8fc2da2240aa6ba41f78cd96c06cb41327622bd9c9c09c79801af" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_4cc5dbacefd9(fc) and candidateKey = "4cc5dbacefd9359a2c12258cf2e7bde9c3c6b9ef6ad9060f11ffcb020f6278d5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4d17acf3be18(fc) and candidateKey = "4d17acf3be18df5270c768f4e7a35215d9de2e5ab95f835f9559e5b6b597e48b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4da1f1fb66c0(fc) and candidateKey = "4da1f1fb66c0311e1164e524c78a3f73dc188df1ac07e6c0872063c8f53aad7f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4db9f15475c4(fc) and candidateKey = "4db9f15475c47d1df06873c390c08d458fbf9b2837bc84e29935f97e7c4d095f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4dbc01e40957(fc) and candidateKey = "4dbc01e4095740aba4eae7045dc6f93e582d49080291a683b463f4f5bccfc5a3" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_4e3b61c6059e(fc) and candidateKey = "4e3b61c6059e70df924bc3c6641b575dbfbdd2c906d4704bef8a0e32f80efa0d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4e744985d278(fc) and candidateKey = "4e744985d27820b007e57f84770f91aaaa1979b55b9f7088fb1c2f672c8b8715" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_4e889ed6e463(fc) and candidateKey = "4e889ed6e463715304681d91b2c7a1370afd846531ecbd0ad5962f7175b13a6e" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_4f07a9044546(fc) and candidateKey = "4f07a9044546bf5680578aafd155254cc43feed2538a91d8078f07954a022352" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_4f9d2d130ece(fc) and candidateKey = "4f9d2d130ecec92879894ceb431e166c85a8d938c733fe884cabdfd201d128cb" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_5073873e6227(fc) and candidateKey = "5073873e62277908d4460a0585c9ea38828a7c7ab94bacbb098f8a3e468917bd" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_51cbc27401a6(fc) and candidateKey = "51cbc27401a69064afe3c9424866c66ddbc64141ea83092dfa90ea9c54fc45f0" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_5201f0ffdd92(fc) and candidateKey = "5201f0ffdd92d3786d60dec2f12ac213f54641bff17bbbe4df93c2bc3699ab3c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_526b03cfe547(fc) and candidateKey = "526b03cfe547c74cc91dcc6a5b77c66e19cf8ee60a8ba0f90a037a4048323a40" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_526ed9987710(fc) and candidateKey = "526ed998771092bd1bef5cdb66b03e1b77c2376bd793b52907d2a645cb589fd3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_52a465efa123(fc) and candidateKey = "52a465efa123a71d616866f540efdd2399c93852bdbfb04de52ed4fecf468838" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_53cf1e2ecde6(fc) and candidateKey = "53cf1e2ecde6d5408a9bc3a94cfe7dcec8a45aa334ada78cf4721d13d506c569" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_53d4fb6830b9(fc) and candidateKey = "53d4fb6830b9e30832ec3067119cacf7d1aa895a2609b658f9e6739678544df0" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_54aec4aa9936(fc) and candidateKey = "54aec4aa99364cb790fcbf5a072383f0363c360a96435ee80bbbb25a9d28dc00" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_552e90256803(fc) and candidateKey = "552e9025680319941858172b1ba5e99664c44ccc5155cad3599ae99e8b044675" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_554a89f34c50(fc) and candidateKey = "554a89f34c50fd3869fe50f2b9d89adfe2ee71c9f65edf65f010ede15c666d7a" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_55a2bc37af24(fc) and candidateKey = "55a2bc37af24e80856581aa073f6bf46eea1dd21163f6d3a336fc066e2eb59bb" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_566ff7c252b2(fc) and candidateKey = "566ff7c252b2311cd587135738fd204eb80629dc8b933d6b5aefa4d7c7a33157" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_56b7c773ce07(fc) and candidateKey = "56b7c773ce076edb8ffa4786e95cf55431f2f3bc939eb1d463b6e0e30384bf82" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_57da0203593d(fc) and candidateKey = "57da0203593dd65b64bf45a2323b9ab9c668e23c29946e8bca623946442c0966" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_580c580069d7(fc) and candidateKey = "580c580069d722e31257c5971bdb28e6528752396594fa2595a55dd7fcf93c5c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_58902c6f8938(fc) and candidateKey = "58902c6f8938ba7d11f246f951d8b43ec00e2d9baf995b5954a6270e969340df" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_58dfb6063740(fc) and candidateKey = "58dfb60637404be019c3ffa09a62f8cb42d1ee1e70178c2601485ebee9f6b28c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_59d3107a69a3(fc) and candidateKey = "59d3107a69a3ce7526a1a25ffb25d25590797ce7c0d6a35743792d4950babfff" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_59dca292cc18(fc) and candidateKey = "59dca292cc18a1c37717e0057444efdd044ca15de01993118f667825dea7c359" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_5a34f47555b6(fc) and candidateKey = "5a34f47555b687cb305af89f40945294595ce41910f12bac11667088c5e3121e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_5bc0cba9c5f5(fc) and candidateKey = "5bc0cba9c5f5b98be3683cb5eef669f339680111f79e4fac864a608fc9184ae0" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_5bfab055c606(fc) and candidateKey = "5bfab055c60657281f6cd9649975ef53c9569da5984d5e5785c53cfac602360a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_5c74647b05d7(fc) and candidateKey = "5c74647b05d7ff2502a105f5ff3d4a3e89e9e39bc9ef0c4ae9eaa0b143afaf1d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_5e4f5bc0d3ae(fc) and candidateKey = "5e4f5bc0d3aee951ee40c1eab2d2f2211eed4665ff08658d7210248e3ca28617" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_5e59d51183d9(fc) and candidateKey = "5e59d51183d994d291853b77a8b42168d6b7d99f5ed73069278c6c579b4893cb" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_5f0c74fd6957(fc) and candidateKey = "5f0c74fd6957ee1d9a0ff974b817335e09110ae821a9c454729848d04e6c1302" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_5f2c633d94ee(fc) and candidateKey = "5f2c633d94ee0fc3dbf2db32b76f105e677c7a5692cbbf0e008fbded7c29ee5c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_604b0bb01afa(fc) and candidateKey = "604b0bb01afa0fb34f71b68dc8d958bf064159c5c32cea8131628d9a734b1e66" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_605630abcc79(fc) and candidateKey = "605630abcc797d097792377201b98a8fdf4590c7c7a916674fd39921cd242023" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_60f26c4680d5(fc) and candidateKey = "60f26c4680d57e4aa7a3b8de4db0618cde06dd94914aec86c1049519acbc96c5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6108396210f1(fc) and candidateKey = "6108396210f1846d8abf8cc7ee4e91824b60cc99bec757a6b8e81fef21ab51c6" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_614596eb4697(fc) and candidateKey = "614596eb46978cbd1643ba3ac7dbf304ab94962134412562ca51b296f4cfee59" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_61741606ad34(fc) and candidateKey = "61741606ad34e16a5ed4aadd7e44403f0031c1cbf2e83a1348d28b030c24abff" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_61777d0015b9(fc) and candidateKey = "61777d0015b94c8584a02c185f00f8efeb1b431f091a25524af2458a5040f2b7" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_61cf099052a2(fc) and candidateKey = "61cf099052a2ed2f45a54b24062186afde9f1cf957cd84534824e1dc3b0db292" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_6205d4249746(fc) and candidateKey = "6205d4249746e604540e3aae580058779ff5b5451f1e69f3f3f4eae537391018" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_63544ec4e079(fc) and candidateKey = "63544ec4e079d0b7393d70f6ad142c0e7513b99619e46404c2570b2c0cfcf394" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_638ecb475f62(fc) and candidateKey = "638ecb475f62b21628de8ee64460a5d89efee17e133bc1fb7300ff3302ffa970" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6476c4f50648(fc) and candidateKey = "6476c4f50648eae3d260fe351d0648dffe5ae72d0bd0b3161426eaf21ca59d38" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_64c61259a182(fc) and candidateKey = "64c61259a18229884974f6dc0f94d7329ae2bfec5601e9c6ce69edb4abacc433" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_65217fa68ed5(fc) and candidateKey = "65217fa68ed5198540e76a72bac7dae1350a46bf1f41d9ceddb4051c8b109981" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_65318fb3ade2(fc) and candidateKey = "65318fb3ade253ac21658a528ac42449eac0c51c4258789e3a8f6c80cce66ee8" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_65e602418244(fc) and candidateKey = "65e602418244e6e2acc12c89fe1c1bf4a86ff9361fb6c9c25f80d7203af49374" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_65f5b07c2f80(fc) and candidateKey = "65f5b07c2f80bc6622a4f2f07f359a2c741b6ca62502faa33a55d89a4eea3e43" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_66e42c3f768d(fc) and candidateKey = "66e42c3f768d325e679d59d4d6cc77f563ebbc9de8fae4ab8a30e4d9c672d1ef" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_67d9dcbe6c2b(fc) and candidateKey = "67d9dcbe6c2be864b332edcee6aa4e3a9fcdf1c916b3e228c3f53b5806a56fc7" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_6a58c2bbae0a(fc) and candidateKey = "6a58c2bbae0a4096d40cb2df9556f0231801e14d98847d52330529f338f758af" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6a5f44d381d7(fc) and candidateKey = "6a5f44d381d74dffb40b861e22498726015333bd27354849a499d74263de390f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6aa2e6347ec3(fc) and candidateKey = "6aa2e6347ec39fd9207a737b474eb416f4836a73a2814584480e395cf11d0fdf" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6b35471b882a(fc) and candidateKey = "6b35471b882a667f61335246a38fbb855ace9fb5414b5960f2c2891b9a3165dc" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_6b5c97c041aa(fc) and candidateKey = "6b5c97c041aa60036f7163acae5eb25926f58ae08dddb58159dee895f7b84407" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6b658f866c04(fc) and candidateKey = "6b658f866c0411b29c9455ccab6eaefcda2c329d80faad166a3ff2b7d7b13146" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_6bfbd4acc969(fc) and candidateKey = "6bfbd4acc969e9491d81d7163e566d5b067a7c438cbccbbb7d06a99cc5fd6bb8" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6c308e91a490(fc) and candidateKey = "6c308e91a49031d40d3d199789fe7ef328235db0bc94ae05b895d575d594c1f5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6c3e4e769ce7(fc) and candidateKey = "6c3e4e769ce7343d46c28e3659e02d3de63fac40f293626c6592285391f9875a" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_6cbb73e2216a(fc) and candidateKey = "6cbb73e2216a8a6bcdd353d39524bb949f76ee56287c8d4f400441ca078077ae" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_6d7a3e025b97(fc) and candidateKey = "6d7a3e025b9711661917d5c6fdcbf9854178d83d4e2b88b2d17f783becc19bd3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6dc2fc40416a(fc) and candidateKey = "6dc2fc40416aacc05e129353d54bad5b5be0ec71f9f0e9cefc645a837129d0fc" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6dddafcb14bb(fc) and candidateKey = "6dddafcb14bb52f52ae64a6b7a19b367c15fde071835280ec217b760f3390abe" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6e189db7c8e3(fc) and candidateKey = "6e189db7c8e34e4758347486d881133b3d90f2645b841d8ee609424144295076" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_6efe2df3af6e(fc) and candidateKey = "6efe2df3af6e686cd8279895df3714df25e067ad4822ae9d5bb0b15325b46dc9" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_6f9e90150313(fc) and candidateKey = "6f9e9015031362c1516cb07f71db9ae933cf9f9380389d37b3ac2d9d7350f6b6" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_705e74778971(fc) and candidateKey = "705e74778971eb94da076ec83c156c3b1f6ea4647b026c25a6466607e4284671" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7069f02bc4c1(fc) and candidateKey = "7069f02bc4c1fe150c43e1176ab15790bb2463cc9ddce137d77821e760c9405e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_70bda12e4b2c(fc) and candidateKey = "70bda12e4b2cbd1933a7443177151c1ef5d07a5adda61fd8b0836eb7d4e1ff4d" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_7115fab320c5(fc) and candidateKey = "7115fab320c573efc309583efc5fcfd2b16e0836cef4442796b97b737b5739e1" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_71846db7444d(fc) and candidateKey = "71846db7444d3d3bf46fb092b11daf6a62d9ec6824701f61aa0bee12fa31fe12" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_719718ae3403(fc) and candidateKey = "719718ae3403eb586bacf5f9cf834c2dd1ae6a040442636856b652577a510908" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_719b0b5b8507(fc) and candidateKey = "719b0b5b85078704c246458cf52c98138e2de6e1d6e1eb8b6d594cea535514ff" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_720b62e246e8(fc) and candidateKey = "720b62e246e8cd3813720e81bca5d0f7dd1f4c03d2de90ac1261a07838091771" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_730245b531c7(fc) and candidateKey = "730245b531c72ae7fe02e50319d35be602a322dcf75808747508dec7383ab593" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_7302bbce4a61(fc) and candidateKey = "7302bbce4a6179cb73f17440705cd2c08a054c3265783f5b98646ae88bbfedd3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7419156631bd(fc) and candidateKey = "7419156631bdc824a3ba8b6c1fcf71612ca551ef2dac0735edde22657cc4824e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_747776c81923(fc) and candidateKey = "747776c81923eaeefd286a5f3b569429281ef34e8df3a364afc4e70b7afa2180" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_74a336629bd3(fc) and candidateKey = "74a336629bd39396f55f6f15367ac8a9f23de6254f27259933f141169a434aca" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_74ac34955f0c(fc) and candidateKey = "74ac34955f0c512cb50e5a34817571491e738dd6852ab67945db0dfd20d403c2" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_74eec7ca3120(fc) and candidateKey = "74eec7ca3120867f85f3b813844f1e6b90594bc19a6cbbbedf73214cc6db8c29" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_76004f4a20cc(fc) and candidateKey = "76004f4a20cc17e15372375f0b03f94eead9cbb603f34761a3b6fe0babcb99f5" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_76157e15fbf9(fc) and candidateKey = "76157e15fbf9bfe60ad4cf21fd9de2a75d66a124eec10f05b26f211892232b4a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_76611dff5871(fc) and candidateKey = "76611dff5871072a9a2269d053c2ca7bc6d75902c8e5e130013ffdd3356e0f0b" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_76a7e3ec50be(fc) and candidateKey = "76a7e3ec50be6c8ae0d1e6ef7f790e4a02cfb6070ada472dd3866e68487b98dc" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_76d39b5e6c90(fc) and candidateKey = "76d39b5e6c90c159d19e4bd305fbddce954edf7b67778f3b119c74b222383be0" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_770db2739812(fc) and candidateKey = "770db27398127b375c3fbd9c9e6d6e5d45a350dbdafdc70d8d5c7193142c3596" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_781188c5b0de(fc) and candidateKey = "781188c5b0def7c97402c97524cb175614c3284e5282f2629a2c920f5aee5f4a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_781833c14e01(fc) and candidateKey = "781833c14e0155ca53bc57f731c2d65be342299d86c24b8e96673f672d4815f2" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7848a480401f(fc) and candidateKey = "7848a480401f5d1cbcd4909dc27e4ad9a35a742881adf9a2cdd8cbe7e4cc9321" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_787dc8180ae0(fc) and candidateKey = "787dc8180ae0bc81fa89881276e4f0c1b611ecf8ca1638a646c4a07db563914f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_788e6bb14172(fc) and candidateKey = "788e6bb14172311e6859c1418054fabf8975a73e9e39886310323dc1ee85e87d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_78a0ddd3c16a(fc) and candidateKey = "78a0ddd3c16af8dccee9748f0eac813e7d841f40312f5e7f81a4ee1914e6b9a2" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_78b7433dcb6d(fc) and candidateKey = "78b7433dcb6d98ae77ffda511149d48a23d71d8a1c70a169cd4ff37b3c3988fe" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_78cf002517e8(fc) and candidateKey = "78cf002517e8432491b7a7299631e5b3ae74ac27a7e032ee689c228089ac786a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_79a0cc3bdb8c(fc) and candidateKey = "79a0cc3bdb8cdfbdf2905dfa66e3bfa72643880f99cc636aeb5f45c0ca2a67f0" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7a6aa31e775f(fc) and candidateKey = "7a6aa31e775fd46a7ba49422db0e60c88976e966b1c4594bb3dc27dafa1fac05" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7a859bfd5b13(fc) and candidateKey = "7a859bfd5b1372058b28d56cbb3bdb36ba59b914df6db0b78d289577511acd69" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7a96b7d1d4cd(fc) and candidateKey = "7a96b7d1d4cddb1be2d0321914ef85b80a48e004577b46e9b2494c668c7636ba" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_7aaf765ee00c(fc) and candidateKey = "7aaf765ee00cc5d239ceb11414ae15d3436b3c9c589e5c8548c5b8aa5230a9bd" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_7af09344b9d8(fc) and candidateKey = "7af09344b9d860e69f3d464940533762d278d2ce20f0e13f1fab40f5ad564bc1" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_7afc13f3bb10(fc) and candidateKey = "7afc13f3bb107eb5679691b64c013d4039f70b7779a41c48e665b4ddd81e138f" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_7bb927a80249(fc) and candidateKey = "7bb927a8024926cb87987cbc0b6765c5450421c964e0ceb7f1ebe1aa949cb110" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7c078a9f9d21(fc) and candidateKey = "7c078a9f9d2144d6626a1bc193360a012f4cc884907febbe07e8e7b5c7f47219" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7c41f29be824(fc) and candidateKey = "7c41f29be8240680d9262fc35372bad80ccab4126b69147a85b2925228624106" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7cf8a2f39bb3(fc) and candidateKey = "7cf8a2f39bb31a24be54dba9bfc4af989a4a080ae1daa3a164845420732c14bd" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7d5edcaa1056(fc) and candidateKey = "7d5edcaa1056fda1961900823b32bcb0c51fc4320e6524ec96f798295fff9b0c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7d752d56dc24(fc) and candidateKey = "7d752d56dc24de48c8f03dcacc3c1f4fe7fac1916c76cb3bb027e2d5cc02d3a7" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7e63f9df9724(fc) and candidateKey = "7e63f9df97244d8306fc54f14b5f2a258ee2d6adc4813ce981be029f8452847e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7eed9c43305a(fc) and candidateKey = "7eed9c43305a6ea1a822d36cac699e7fca1f007b95541d1a03d995b1e9d11e86" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7f3087ed5e31(fc) and candidateKey = "7f3087ed5e31680a66428bdd21a3a2c0f1baee280d48c01c1b062be1c4c5c495" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7f650776b91d(fc) and candidateKey = "7f650776b91d30526914a05d8f152423dea545e1e0e9dbc27136665b1f32dd1a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_7f6e36cc5c66(fc) and candidateKey = "7f6e36cc5c66f3e6f699146a3ac4d0761d58143b69b9e39e38acd6dbe30adec4" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_801a34c8399f(fc) and candidateKey = "801a34c8399f09c3a4b440abd425399ef4d175fb25ff5b11b3e2283edaa3aad1" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_80534bd92197(fc) and candidateKey = "80534bd921972bd165f022cf36472f12a8f733b3a8bf200e09d51fb01dfac484" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_81245c01f5be(fc) and candidateKey = "81245c01f5be8eb58d00665966d2e9acceae042d14cc243ba48043f2e9b5add8" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_827d6cbe32e0(fc) and candidateKey = "827d6cbe32e08324b62d1d4651148748d251c17635b299f6f4aed252558bd99b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_82fc25bca7ff(fc) and candidateKey = "82fc25bca7ffaefc902edbd5b0280fa04775a0f09e4124dab12a79c00caa9ab7" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_839da668f685(fc) and candidateKey = "839da668f685dd7812b0e411ae6c2e9a4731797c0578bcdadbd8cbf80feb1dc0" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_83d6ce5a2a91(fc) and candidateKey = "83d6ce5a2a91335cfcb45488d612010bd0c0317adf9ce2c6a951581b44ccdb94" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_83e637dc51c5(fc) and candidateKey = "83e637dc51c5e14601b85aa824b6641ecaeb5c19376834c56de2ee9eb0395e02" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_844124ef1acf(fc) and candidateKey = "844124ef1acfd9fbabfa2782646b38d85f3f33db3afb2e0970cfa6291fef2f09" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_84549280437a(fc) and candidateKey = "84549280437af7fe3bee5f3417dfa86a78a97e338daa8d5295e2d494a16d23cd" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_847b153fb914(fc) and candidateKey = "847b153fb9148f9cf794ba56e3594ed5d5c66cfa8777b8536b1960b36a9aa9c6" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8664e82db021(fc) and candidateKey = "8664e82db021ffa067748b66f8dc21eaad53a134aba333c56dc0587eaebda50e" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_86cd4b762319(fc) and candidateKey = "86cd4b762319f23fea6d59270600c0b95dc909a84411a07d679f9177759fc45b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_87f0f7473eb8(fc) and candidateKey = "87f0f7473eb8ce94ba55d72b6931bc0bbc2a6419e7ec1f811be5dcd4a4b44eb7" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_880619aa5fa9(fc) and candidateKey = "880619aa5fa96916de647bb1f8e1819999cd89ccd78cca7c22634b2c15ac71d7" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_88b8226d1e82(fc) and candidateKey = "88b8226d1e82b325c5824523e02d697ff154495c7758a3cbd76a97c609bb1364" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_894e7801c6bc(fc) and candidateKey = "894e7801c6bc57207251839c95711d319138020619c10c25725d9bec5dc1745d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8a2cfbbad619(fc) and candidateKey = "8a2cfbbad6190bf529c76da60bef72e59dd174d2ff9c8bae04cb7e2f95fb998a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8a73f343a98c(fc) and candidateKey = "8a73f343a98c257f2eaafd16020920d52cbe6f56988331e4b35440bbc737b23f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8ac157df70f4(fc) and candidateKey = "8ac157df70f409148b6dc65a0fd85b711c406b6651c1b4f1eaf02d17f9954dca" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_8ae0abe4b0ce(fc) and candidateKey = "8ae0abe4b0ceb34c320ad82270e78563fc00825aa4525128f9ac2af0fc1e5e62" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8b1d784259ac(fc) and candidateKey = "8b1d784259ac4390bf46419b4144e45a4755a65f1ccc24b1dd1c70f1b584872e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8b79d9518491(fc) and candidateKey = "8b79d9518491ea414573bf015140550895eedcc2381ea72389c4e7cd2c37c056" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8c3c0a1b2049(fc) and candidateKey = "8c3c0a1b20492d9f42d537d9fc87d82b08dd8f5fb7baac4536f819281b2c3a9b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8c5b2286ad14(fc) and candidateKey = "8c5b2286ad142c02828a926a042382cdd5b161cdf0d351481b99cf998d950f3c" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_8c9a69408dd9(fc) and candidateKey = "8c9a69408dd93c7fb639c2e4f180d1bdd745ff364565783369a01a2d3e59ad07" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8d6e521058ec(fc) and candidateKey = "8d6e521058ec1b2e6f3a6ddea08cd6c03f313d90471b7ace82c995d582353cae" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8dc97abedbf4(fc) and candidateKey = "8dc97abedbf471c7acedb7448704ed5bb8c7625a42199d6c24585519863557bf" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8df6dd16b4b7(fc) and candidateKey = "8df6dd16b4b7fdcd36479e84fd0f8608c7bcaa0ecae0110972ea9064dd4471fa" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8e0abb922d59(fc) and candidateKey = "8e0abb922d5974007822247bdf64d76e1c21fe4d549f11f8e6db63049ef547ce" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8e0dc037f9c1(fc) and candidateKey = "8e0dc037f9c1bd142ac61769b691c7ec21b54725a171963dde328924a3f2bf56" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8f77ca75bfe0(fc) and candidateKey = "8f77ca75bfe06920b9218bed5bcc8e6bd22fba104abeca52cd3b7d5f7f5b2174" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_8fa3653ed148(fc) and candidateKey = "8fa3653ed1486c20c278b797878a7beb853ca8290f93e6f6f26525a3489d5c72" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_9049e59926f8(fc) and candidateKey = "9049e59926f8e127c153133b622d8d09ab1793c60e5326691aace8357f078e06" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_917daf314c92(fc) and candidateKey = "917daf314c9225fc6e77414bb0386a0c0e5338adca19748cfd026767222f2c5f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_91eff1c9619b(fc) and candidateKey = "91eff1c9619be0556f933c8ab64ea73bf788b79777085258491c39f5c95ad195" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_92bba19f38c6(fc) and candidateKey = "92bba19f38c6fcf69aaf26ad240131c486bdf38c2a1186d18dd764eb5660ceae" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_92d9aeb44493(fc) and candidateKey = "92d9aeb44493b5587ca7362655c88e9db7b262c5dba671d57b175e659f3c3c76" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_942b9ebbc2c8(fc) and candidateKey = "942b9ebbc2c84066be76a79f9886b9c64da4f51ae65114677adccba50121d473" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_94c807a62c30(fc) and candidateKey = "94c807a62c30e1a6ef2ed4600cb3941516ae274f671e81ec5896a8970833468f" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_94ecfe9a9d94(fc) and candidateKey = "94ecfe9a9d946c2506a338d8707b5e473f81ab81af9c6e03f60efa16f95c81b9" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_950d82f3c98b(fc) and candidateKey = "950d82f3c98b5b8fd892d674bbd13f305d9e7b0d572db8cb8ceb81969c79abeb" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9573fc4a66d5(fc) and candidateKey = "9573fc4a66d57a550a8469e71b2a41feb487e91a9cf49da8eeee40a4f3e3b720" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_95c993a7ce52(fc) and candidateKey = "95c993a7ce52f4e39626139acd08e77d00b13b5f227bcc992669add2826cb54c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_96af8b53a30b(fc) and candidateKey = "96af8b53a30b9f373ef5ec89bd2e9e90935de91ff2bcf57341b872c491c0426e" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_972c4c9d7f96(fc) and candidateKey = "972c4c9d7f96969f9c7020e08aae079bd349e32823604c03e09816f55b665681" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9776874786a9(fc) and candidateKey = "9776874786a982790d93344f83e8abf14924848935603a23882d014e0818bae3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_97ed48c79481(fc) and candidateKey = "97ed48c79481bab1b89f1492f783c1131b9b341d8afcc2c8081cd493ab123d7a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9823df5db8e2(fc) and candidateKey = "9823df5db8e2cbd25ae22e9364c189b0905d92ce3906087cf772852f0857f1fd" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_98f474da8ce4(fc) and candidateKey = "98f474da8ce4b0f650edbad093c3c49fbe581dd22fea5d9ea24f0c8232b9dab8" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_99e191fe18a1(fc) and candidateKey = "99e191fe18a1f822196537956e04eb2477b254cccdfcbb975a95934e41134353" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_99f9cb1b7521(fc) and candidateKey = "99f9cb1b7521931c403d9be345e0e4a432aa1fc89658b5975fa6f55cd488c79b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9a0dd2e3e6b1(fc) and candidateKey = "9a0dd2e3e6b18fd79f17cb75246a900aaf4da493f9da01a3ab4c90cb83171ca8" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9a3fc40ab42b(fc) and candidateKey = "9a3fc40ab42ba31cfafd25f3a15208dd389f725c6be5b062e60bf1d329d5f508" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_9a64a7a4f1db(fc) and candidateKey = "9a64a7a4f1db1b7f531cba7c3fea6368e79b5e370dc63a99a1930c7a1dbd1270" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9a7ebc21bee0(fc) and candidateKey = "9a7ebc21bee06f344785c2093a6634c927ad559fe8b7c8c59b9cd526229bc639" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9adbffea2c94(fc) and candidateKey = "9adbffea2c94886627f992d052815a24ed35c87f54278b50c35972bbe6da6c03" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_9b10e520afb0(fc) and candidateKey = "9b10e520afb0153bfef00cc60266a5b4c47cd726a7e0e727de223a039a4ce0fb" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9c4fa65482cc(fc) and candidateKey = "9c4fa65482ccbcdd22d0b1db3e987ffa7b869bdd043e6bc2e9bad5fa8393ca49" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9ca064b0ba60(fc) and candidateKey = "9ca064b0ba607b4ea6b2908c58a50878227f8c8421fb7d86068e6603302560c0" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9ca8b1337b63(fc) and candidateKey = "9ca8b1337b63ebed7b73f2eee638bffd7f8a35562287b607f385c79b68b47493" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9cd9d604ccb1(fc) and candidateKey = "9cd9d604ccb111c45b81c04af374b7ef14c757c4c78952a906b55a86b99ff117" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9d00d78ae7a1(fc) and candidateKey = "9d00d78ae7a1f83ec84c856935ad35aa04eae47feea0143d463d385c06066f37" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9d72a3c1e077(fc) and candidateKey = "9d72a3c1e077d6c1251510f34682103f78d801091debde423494890ceb7b7bd8" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_9d8455ae8ff5(fc) and candidateKey = "9d8455ae8ff5e8e7e1c984e25062647a50fcba95750313ecbd0308d8a018ed0f" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_9ecedf434bce(fc) and candidateKey = "9ecedf434bce19178a4afcf95e745a010d08c9230e3d74c96497393b91bb3c7f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9ee8b392d213(fc) and candidateKey = "9ee8b392d21346b64b6174966442a67c78486a6488c8bf1e8749ff7e0b045312" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9f105b973dfe(fc) and candidateKey = "9f105b973dfec1bed9fe727e2a716980509a704fe576c5832c1be0ee767c7306" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9f7e768ab04d(fc) and candidateKey = "9f7e768ab04dae557ff65e6c79ed7738de117419458db777abf3982aceb0a1ad" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9fae2c84d0e0(fc) and candidateKey = "9fae2c84d0e0019b5d035d6d63f7f7cbb8aad5ef59ec28548af831dd713cb025" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_9fccf4b3a526(fc) and candidateKey = "9fccf4b3a526ef06692dd17f26ee0e57ec54c4ec6ddb6672c2f0eef36212bdfd" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_a068c25e2e69(fc) and candidateKey = "a068c25e2e691eb148f1dcd8ce7f7e31ce192ffefef3c4e602c7ccaa593102e9" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_a1c114b4b21e(fc) and candidateKey = "a1c114b4b21e87d8e4b385e50c7b0482269545e189f02a41aeda93b7490ebe97" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a299fe8afc57(fc) and candidateKey = "a299fe8afc57f5cb73f519dd016672d7d9e381645be73e2f2c54fd69c2b3dd51" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_a29d2113d7fc(fc) and candidateKey = "a29d2113d7fccd2a34eb33d4e046130cbfee7d067c2fc30bebd443974aafc700" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a2cf8aec9115(fc) and candidateKey = "a2cf8aec911591494709628022bb0cb12c49564433b5c8340ea01fc4356e883a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a2d871dc0c06(fc) and candidateKey = "a2d871dc0c067b3194da83339cb34516977ca64b25af32d8529cf040ce77b417" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a31c3a346bc5(fc) and candidateKey = "a31c3a346bc5d316f6544303677c2c1bf7187ba16d58834a8cfc63fd6bab57c3" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_a362ce01b769(fc) and candidateKey = "a362ce01b76941ebbbca4c8c50860d13b720a1a7ea224e76659f7bba7fb17bfd" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a379dcef374b(fc) and candidateKey = "a379dcef374bfd99c6b4e0af09d26716784239cd1d3ff968873ca8324ba5f71b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a3b2375fd9d1(fc) and candidateKey = "a3b2375fd9d1b732626c6eb34cc3470c41a847aa6c47e78d2c0eae3b943bb319" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a3c6519ba16f(fc) and candidateKey = "a3c6519ba16f6af097142c39732b854764ce537cff4e85843118ef61a1f8e89e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a3d1ff69c5d6(fc) and candidateKey = "a3d1ff69c5d6097c847d141a474f453c944eb8c844dfc8a84fec33be65ea440a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a48877416a4f(fc) and candidateKey = "a48877416a4f4be2b832b18e835cdadaf12e3758e02964c1bb006c0e3049bead" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a499dcd7a9a4(fc) and candidateKey = "a499dcd7a9a494abe8e04ce79ec749712ee04960d0b24729ca0c79db482fbeba" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a4fcfcae1221(fc) and candidateKey = "a4fcfcae12210abe554f436b51d7c700290b94bc07357372b97d95a5a29ad0cd" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a5943f50f3fa(fc) and candidateKey = "a5943f50f3faaef5ffb029194799d90d378b1631fa7b898b16d198e0d348a479" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_a5cbea6e4206(fc) and candidateKey = "a5cbea6e42064da2bf9cab53334651974831603019ce15bff96ed976cae32582" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_a630d6adc4da(fc) and candidateKey = "a630d6adc4da1e2b49723cc9b88132880ef70ee980d42c2516e7a7309282b2c2" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a64f4f7418b7(fc) and candidateKey = "a64f4f7418b75b763b9408da657aaebd6097e4f458146cb97dd9691ac0388f8d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a6abbeb04de7(fc) and candidateKey = "a6abbeb04de7c9982b609fe734b840e05544b31c34d93d44a41231531f4fdb54" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a6cef013bc46(fc) and candidateKey = "a6cef013bc46a272b2e4b678cd57c27c1540bf8307917d1f1a206bf1f6f50fa2" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_a6da256abe8f(fc) and candidateKey = "a6da256abe8f694d1b77623679f1ae43d2a17efb137e73cdb037c32e1cc3c061" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a7d80d109d2a(fc) and candidateKey = "a7d80d109d2a3c5e9fdf79072c5a30988321edb09a06be1bcc4a7c368112151b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a805c15f95af(fc) and candidateKey = "a805c15f95af6df882d41638290cb820c00291166db9984877d7785f99e7107e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a819ac1044cf(fc) and candidateKey = "a819ac1044cfe6dfea52fdc1d92b74c74ab873501f87d9bfa1ddf6dba28699dc" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_a8632d4b82a5(fc) and candidateKey = "a8632d4b82a5facb56b28768f592606d1c90d0efe410a7bd8b34da321996016a" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_a8b198112a6f(fc) and candidateKey = "a8b198112a6f827b2cc77d311706be7bad714353b5eb47a8fcd27e2c7b125d66" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_a92e716e82a9(fc) and candidateKey = "a92e716e82a9f21c1f545d0cc0757871a49e994947609938ad7fdc59ff75fd4c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a93ff8aeb00a(fc) and candidateKey = "a93ff8aeb00af0e66cbffbc0ba80785de60bbd7b77dc3e2bdf29bbad4f430cc5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a965ca3aa6bf(fc) and candidateKey = "a965ca3aa6bf5f2432b90bd4a9d5037f331873bf322388b4dfc3a99ea55a7045" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_a9ba4991a7df(fc) and candidateKey = "a9ba4991a7dfb402d0be8f0d87714b365d8a6a82eee6aff09f36a034cf758db1" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_aa4d76c9dbcf(fc) and candidateKey = "aa4d76c9dbcf37f50d000927215b4e82d08ad396cda2146225afd6dece13ea5d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_aa8e289e7e5e(fc) and candidateKey = "aa8e289e7e5e01cad0a08174f0fb7d9168f4e90152bc3ad453f090dd4f72c78f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ab1e13c2a970(fc) and candidateKey = "ab1e13c2a970e26dcbc688f3121d176119bf1c3fa41d453cfdca728f837e44e3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ab901c3349b0(fc) and candidateKey = "ab901c3349b0e2224cb04abd18cf0350f7ca9323998264268fc996af9b6c5455" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_abb45a0f6c82(fc) and candidateKey = "abb45a0f6c8258b8f1024dbb21bdfc784ee5c48f1d066ab1360b676cbe90e454" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ac294672ffe1(fc) and candidateKey = "ac294672ffe1922ece8ad3a78eb3024b73904590647eb99404b013f0c2f86cba" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_aca8c9d9a698(fc) and candidateKey = "aca8c9d9a698267d72ed61a93946fe3cd1dc2f0cd5c83a9d41ec1c45149de161" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_acc3b65632d0(fc) and candidateKey = "acc3b65632d0ec7eeecc6f7aa68b25744062923cfc77fc299e6cb813538c4c8f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_add1beafd1f4(fc) and candidateKey = "add1beafd1f4c9626e0c8936ee7e7adb06934cb7bd7b9caaefb95ebcbf3a92a7" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ade1055382a3(fc) and candidateKey = "ade1055382a39d58db43c13c33aee0cb3f2a9898afde44a471bb70dfc9d60a45" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ae65d20579fa(fc) and candidateKey = "ae65d20579fa1a2ef9c6406d9f301870d1d3383334ac85fa08ae657c40ff8213" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_ae86a8e3ffef(fc) and candidateKey = "ae86a8e3ffef5b4fe17a888c6c1fddb09a6354423c572f0e3c3bf0e487edf45a" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_aef38647b9bd(fc) and candidateKey = "aef38647b9bdbcd1008979d379c0d2bf1ce2da67aa93a264937338e1c470bf7f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_af42aa89da4b(fc) and candidateKey = "af42aa89da4b3d9d7b650950e4d12f1c791e776ba381fb63e148747b5f46229d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_af4a458aa29a(fc) and candidateKey = "af4a458aa29ac2e9affe4d76f00de83d8c021043c37fa306e2f18a389aac98c4" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_af51dee088a3(fc) and candidateKey = "af51dee088a3e6f5b577f6c6eb1a3e935194695c0658eab320497df3ed0b3f8a" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_b0ab1ffd1f2c(fc) and candidateKey = "b0ab1ffd1f2c2d93cc3d6f34a022aea1f391338d328af3aa8df04c22bb5d345b" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_b1143055ff8c(fc) and candidateKey = "b1143055ff8cd523b02c6e082530b801168e64a39d27c3ab8b5be5b3d6fcf760" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_b127f482b757(fc) and candidateKey = "b127f482b757a2aea54fb6470c9dc6f6427c7d44f500b3f0b6efb52f89f02964" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b1436d91ead3(fc) and candidateKey = "b1436d91ead3432bd4130289c6d8cf4e7f3c1ad78dbed61c5acf814f152c2d65" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b29bc67604de(fc) and candidateKey = "b29bc67604de2ec20363370c7b246b232b5e856d24e4fb5381112accea68b600" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b2d5644887d0(fc) and candidateKey = "b2d5644887d0d82a8a9678630f42e910d7501aaf1d08738e53a82907ec859b89" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b2e1f2f6b52e(fc) and candidateKey = "b2e1f2f6b52ef6f7580e53e7f56f4a8e22aab341521f805e11bb0b8774e3732e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b2f69102c19e(fc) and candidateKey = "b2f69102c19e99a540969eed83c380eaffa2438a3529c31631c68a3daf4ce3e1" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b3af4d49a1bb(fc) and candidateKey = "b3af4d49a1bb54bbb7a08317cb2a268064a236dd12c84871e86bd3b576b8c11c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b3f7ed848bb5(fc) and candidateKey = "b3f7ed848bb584ba0844a1b7c84853e6010fd6d67ae994329368579a9a4c4af1" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b4745116c076(fc) and candidateKey = "b4745116c076995bda49a6c95a931b7cd59a4531caee02dd44c3d322dd0da0aa" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b4a2c2cf421c(fc) and candidateKey = "b4a2c2cf421c0d40be88fc34be2e2df3ca8de6184e37de8bf2b727b2563ad46e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b4df0dfb058e(fc) and candidateKey = "b4df0dfb058e7f89a4ec11d7b9a011cfe23d85ca931239f6732a4d4fd5a809c3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b54d239f8758(fc) and candidateKey = "b54d239f8758ed3ea316d38e04fef04df60f355ec8106a6e5179943cd73be6d4" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b597561725cd(fc) and candidateKey = "b597561725cd142826495b9a247c56a7c90b531234c8ab8e96a84add733db034" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b5c4923f987c(fc) and candidateKey = "b5c4923f987c7067e73c7f3535c0708b27717bdf10e64355ac1e9b4f4ff75990" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b70f6b543836(fc) and candidateKey = "b70f6b5438361d09a9f7486081ce1e3c37a1035e589ccf8bc69d7c64e647254f" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_b7a4905740e7(fc) and candidateKey = "b7a4905740e7016b3177351292a661f2da73d92bdf8aa5cf4677ad33a954af7a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b7aa9f03fc6b(fc) and candidateKey = "b7aa9f03fc6b1986b6e9f894b70f7cc6955030157831ee16e50621278a8dc363" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b7e8e94ac02a(fc) and candidateKey = "b7e8e94ac02ab81a080e0e91cb4ae650baaf8c003a90dbc8815e2b7bd32f7135" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b7fcca796930(fc) and candidateKey = "b7fcca7969308dd4f8238263453d9413429ef6887e58c02efc1bf643c38ec2b5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b82421c0cc54(fc) and candidateKey = "b82421c0cc54e738015d6b9945dd2a710121747ed3680419608f0a14ca5408de" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b8fccbb13f69(fc) and candidateKey = "b8fccbb13f69b338ffd378802cbe0de1e788262437e976c8f24ebc02b9536c3c" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_b919c7348e51(fc) and candidateKey = "b919c7348e515fa6fbad08f9328d77180896d5c50223e681cfdcf4200c7c26c9" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b9903ca70f8d(fc) and candidateKey = "b9903ca70f8d16fbdb853dee751ab63432cf913d1653649de1501d8a8ee97f0b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_b9e9e2af7064(fc) and candidateKey = "b9e9e2af7064e9b716e58edce5e88063c9a6546a7059708c877ec780d3d33eeb" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_bba04282e958(fc) and candidateKey = "bba04282e958e2e4aaa42d8c92e25f7dde8bff1b7c1bed79fdf77ab981958dd5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_bbb03957529d(fc) and candidateKey = "bbb03957529d032d43d710569bd61636b87cc1568cfe4b43c973f502716c9582" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_bbbca98a0469(fc) and candidateKey = "bbbca98a0469b514904fc7f632b093961e3adb0600cabfd4908c1f90fbcc768f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_bbe0a2518472(fc) and candidateKey = "bbe0a2518472b5c34c6f9b7353afc0da07b4ea3ca49fc3bef45291f0acf1804f" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_bc1f969ac2d6(fc) and candidateKey = "bc1f969ac2d67b0f9a3bec969e9c7ecedcdc779066ca08c041ea91fa91f135bf" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_bc6cf6403893(fc) and candidateKey = "bc6cf64038939e76d1deeec70a57ac2c2569508c32319cdd745675750665a3cb" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_bc82ffc00442(fc) and candidateKey = "bc82ffc0044292c85e73d7e40a69c4eb6f8db520408055bba07dc90070021cbd" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_be37d7685afe(fc) and candidateKey = "be37d7685afe6f5c0a1de6686d18ec3b6108e0a2555befa7fabb1b94527eba3a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_beac50b20be9(fc) and candidateKey = "beac50b20be95b478583fbd9a406dde6c40fd09dd4a75efcf0ee6d1eb01e519a" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_beb01cdc0132(fc) and candidateKey = "beb01cdc0132b5ff252ca3432df3d47cbf6da062c1e6a6bd4489c718522bc6aa" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_bf0f1f9cd09e(fc) and candidateKey = "bf0f1f9cd09e274a02996214f914881702ad83f423cc530c3827d87c5d02140f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_bf1b6d06332e(fc) and candidateKey = "bf1b6d06332e5a6448551b6ece19d3f1f83f653153515cf737d47251cc1c0bb4" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_bf1eaf83eac0(fc) and candidateKey = "bf1eaf83eac0a72a13da56c6aee132d2061a8ffc5a938e34280b4985f6d217f8" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_bfbb5c92e279(fc) and candidateKey = "bfbb5c92e279055d434edca13dad59496f7ac609cc835f17ec37f4922976f078" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_bfd53100bc0a(fc) and candidateKey = "bfd53100bc0a725efbb01e6f35b52eaf70b884623b3ded4acc4965d8ca73a2c6" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_c06875fc7ebe(fc) and candidateKey = "c06875fc7ebe201319114c9a1a93c56f92364ac3b6b75026f6881ecc497c07ff" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_c0ed8013c5d6(fc) and candidateKey = "c0ed8013c5d6b7fc8dd252dc27b88bdf9c2bb12eb5c796dc5ce7087b0d5b20f7" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_c1b2521872f6(fc) and candidateKey = "c1b2521872f6508ee9005027625520e566a0df3e10df4fd755979ee4877e9a36" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c1b3f060258d(fc) and candidateKey = "c1b3f060258d316d375149d50cb5bea7bd02329a56d8f16bdbb93dfe0a9296a2" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c38f3c3c94c7(fc) and candidateKey = "c38f3c3c94c704685c8258daecdb90d17b0f9ea75ec8d71d79a7b0fd48fd6d61" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c3d028769d9e(fc) and candidateKey = "c3d028769d9eba38bf514bfaf638e85ce0aab3531ebd7bee066fb15691f17963" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c409464d507b(fc) and candidateKey = "c409464d507b254f351f58dff9f43d648471eddd7f1c21e7f1ef83c7d0ceef63" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c434aea87198(fc) and candidateKey = "c434aea8719859cad4001da21abc27c66f946f5b8082344909a922b09920045f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c4554e2d29c1(fc) and candidateKey = "c4554e2d29c125f55b0c11803fae91a08a026074c178d7875744f9f35a59f2a9" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c4e12457f9ad(fc) and candidateKey = "c4e12457f9ad7903f57b86caeb95ca767585655ea5aa83d69c261641484dfdef" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c52091d466b7(fc) and candidateKey = "c52091d466b78996cd63f9be39bc5cd7edbd9650a5fded685b0bc14db76a4226" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c55c1a9422fc(fc) and candidateKey = "c55c1a9422fc5cb73ba0d4bcb738d26e1844c931175eb17c0772beea02e4c60d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c6308d384ce7(fc) and candidateKey = "c6308d384ce7f5cc723482adb5c643eceec7fe30422b8a8ff02c94b0fbd38677" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_c7e036472e03(fc) and candidateKey = "c7e036472e0353976b95497062f156c9807d626f5763994e45037ce9aeec0644" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c806971dc9bb(fc) and candidateKey = "c806971dc9bb30beff5788b36c8810d741a7fcb59b1efda287d6098d876fdf1a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c91f3e4f4f67(fc) and candidateKey = "c91f3e4f4f671672a48254941741b13fb99afce7f4a1d3762bb92905cb3d4ef4" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c95aeae82f64(fc) and candidateKey = "c95aeae82f6441b5e327f2d5e22e1c1db2a103997d5a6ee2281abdd5b17ecd9a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c9a9c9334ebc(fc) and candidateKey = "c9a9c9334ebcd282bcddbe5150794a0da930637ba3926bfce7ddd6da160a4b3e" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_c9b0416b133e(fc) and candidateKey = "c9b0416b133ea6a3327f1d8f134504b1d5f3ddcf5a41f07764fc967dc2c8c37a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_c9fb7ec56215(fc) and candidateKey = "c9fb7ec5621542e4a3a955427036e47aeadadcdca4b0c9794e3108af31478cc3" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_ca460a316498(fc) and candidateKey = "ca460a316498b308988228d9123332e7077bdaca1023ff861ddd89ab52a1309d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ca6ac64e4e25(fc) and candidateKey = "ca6ac64e4e2570470c1dba3767c7e402fa241ba0d96c35d6ae9dd4b8b256a379" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_caad23b48e29(fc) and candidateKey = "caad23b48e29e69c640b8a5e4a801387f35f919ba406dc8f9b8334d70ec44fc2" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_cb1b6cd188d7(fc) and candidateKey = "cb1b6cd188d7af12a3b2a3f414d06eef74b81fc7b33ce553ccfbdaadd87e266f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_cb3adab16b73(fc) and candidateKey = "cb3adab16b739a153def9eb2376cdc2ac1d435b064ca51c5c680962d4e176f4b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_cb699fe926cb(fc) and candidateKey = "cb699fe926cb16ea44634c19a6c1b08335548eb1b5e68b4ad2a0328d4283c9dc" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_cbbba3dde70b(fc) and candidateKey = "cbbba3dde70b9c17411eb383a9e40e7987d794b5a870b4f0d1b3832fef7abd2c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_cbd377493e60(fc) and candidateKey = "cbd377493e60fc4ad8d580c6c1baee43cd83fb5712cb9cd3f4c16f4e8a662299" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ccc626b98964(fc) and candidateKey = "ccc626b98964c0efea48800d27d3d02d2dc179be84d86170cf09b9c9f0eb18fe" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ccdc271749b3(fc) and candidateKey = "ccdc271749b3608478e4e54d1ce9e8abeff6985a4024470779d690801a493106" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_cdf98ece53e1(fc) and candidateKey = "cdf98ece53e18762eb0116875f361bac85ed099277b9e26585932e8786e0d15e" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ce40015793fb(fc) and candidateKey = "ce40015793fb82008b40f77385812aa6e8fc2d22b38850b1ab6db47c6a6844ad" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_cf9ae457a6ea(fc) and candidateKey = "cf9ae457a6ea4fac9f25013c6abffd146a3c9eb0fa467cf3565c98a587209846" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d093bcff7d28(fc) and candidateKey = "d093bcff7d28d74d9c1c3c0c743d66877cdb9384ed16ac4335f0974ffad3d0f9" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d0a1475fd9ef(fc) and candidateKey = "d0a1475fd9efdb3d6d54ce39ae3fd4c2c51bf7e0ac691f08bb52dae89f825c83" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d0cdf15ead1d(fc) and candidateKey = "d0cdf15ead1db3e88867dde6e3272ca7ac7daa8078225d845071119c1d2c295d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d166dfd911cf(fc) and candidateKey = "d166dfd911cf07b0ba067d7651465c8dc4a6534eed4f43e0dffdcf2852862f60" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d1bd429a0514(fc) and candidateKey = "d1bd429a0514314723e7a86539c1614fc6108823e3a6d729cddc05d2d2423aa1" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d25264ce8b55(fc) and candidateKey = "d25264ce8b5571b89f757379daec09a86ee2e51214f1555a2db20d9691db96e7" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d2b80a2da667(fc) and candidateKey = "d2b80a2da6672007b3e6458f4c57a4689eff130f639bec8b629587563d8784b2" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d327e6165146(fc) and candidateKey = "d327e61651461e91868a3a3f33d12e05c3fcf08d9bb77011c8042642a2227a01" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_d328fb467fde(fc) and candidateKey = "d328fb467fdecd7ea2c63ae0a0d78bde8c010ca9ff130be7dd6663fa30b15eca" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d374e8e164b9(fc) and candidateKey = "d374e8e164b91dc6dd888739442ab42972609205b4d938cee10d98d3257b3bc5" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_d38be7d98b2f(fc) and candidateKey = "d38be7d98b2f99c6ce2bfd46e47fd2f696ef2790e243ab9411e3864f165111eb" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_d399935fe921(fc) and candidateKey = "d399935fe921d95a970cb94edbca9e735ed3189a092f1dff20b1f3021478a7d8" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d46fcb96b623(fc) and candidateKey = "d46fcb96b62304220146be86eac79c10c4d39ed108174bdb633f8821a175c2bf" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d4ad6cb7ce74(fc) and candidateKey = "d4ad6cb7ce743a5a37498550e5bb8eec082d300182760a098525af17c275cc19" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_d541cd0558cb(fc) and candidateKey = "d541cd0558cba0f782437c1415a12a0149f9a24e002b29cbca163592e011e9de" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_d57cc9df7c28(fc) and candidateKey = "d57cc9df7c28793e869fda6a3dc3912ad56f8df7cea3befe0e315c2f156627d6" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d5841f23d3fb(fc) and candidateKey = "d5841f23d3fb157c87553f94d3972bcae2bebe4983a194790f05fa0014932749" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_d5d1786d6391(fc) and candidateKey = "d5d1786d6391c17980b5de9171ea93067ce8f46f0ffb30aca5fbcf5bffb9cd8d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d7bf216bdf86(fc) and candidateKey = "d7bf216bdf866a78e5b9b8bf1b2c2e7f22c0333ef21fba72e217206edd233553" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d83ab7e8ac1c(fc) and candidateKey = "d83ab7e8ac1cbe844a5a1c648a18b74865dfc11f544208a68d876c7d178f5fb0" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_d84d5ba6b155(fc) and candidateKey = "d84d5ba6b155e4893b645cb6b65e9a3374f72220216ba7f16c75d76471fc555f" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_d9d277c94cca(fc) and candidateKey = "d9d277c94ccaa120ff02f846633f22a927b941626f28661da8e90bd8266deb6a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_da5289078669(fc) and candidateKey = "da52890786696af258eb857baf17c1cae98a29301141a515fad91cbc52a29102" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_dac5462882a0(fc) and candidateKey = "dac5462882a0e4176aa9074e7eadfa0f492b0052a69e8845a8b2427fb0448d58" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_dae67f072d80(fc) and candidateKey = "dae67f072d805dfb39f18094dcdeec2fc46f85458c5afb8fa237e3be0d31b5fb" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_db37c2890276(fc) and candidateKey = "db37c28902762bf2dad57e12e0741fab01efb097aa5f6fe04a4fe43ec73c0240" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_db7b3366562d(fc) and candidateKey = "db7b3366562dcc5432b7c6eebae84f29a5336180dfaa7770938d72d983d238a0" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_dc6d48128ba1(fc) and candidateKey = "dc6d48128ba1a0bcd90b00e644293db1200c3f02a0c63297f2f99335b7776219" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_dc83302beb77(fc) and candidateKey = "dc83302beb77a16f75b445ca157238a69aaf1c7b4131843c8fb6a819637eb45b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_dcf0308001ed(fc) and candidateKey = "dcf0308001ed072a6b27d2c0943d5d7cb194a86cc959ec030d95c3a57d6a75de" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_dd4680285b42(fc) and candidateKey = "dd4680285b4227822ad24a83cddda51459f3fa82abf9963123b7190eb4dfdc07" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_dd70b89bb0a5(fc) and candidateKey = "dd70b89bb0a583be7770e810a9e6a4a554478fa9a58a0cbfbcf0ca699b36550a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_dd8f3a6a163f(fc) and candidateKey = "dd8f3a6a163fcffb8396ec5ef36e104a8ed63860b19e6f5dda4bda542ee2f02d" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_ddc95d290c50(fc) and candidateKey = "ddc95d290c500642e8e7796492a8e7458adfa4764132d9a5148cd323181529d7" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_de1e4ee66635(fc) and candidateKey = "de1e4ee6663549ee5d528c9c1e32de1d57f5fd8778bdd98be36deef7f035752c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_df3f69c50b25(fc) and candidateKey = "df3f69c50b259d14b3dd6afe0484a1136a7478040436315fecfbd9abb0117f07" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_df7583b86b27(fc) and candidateKey = "df7583b86b273ce2f796c4f9bcf1a35ea3beb99b4b11b1d27af356233aa42ef8" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e01d5f6f4e41(fc) and candidateKey = "e01d5f6f4e4186eb6308ba74bc63877bb362a6849bc0ecc7d0e732def1958eda" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e06689e4b27a(fc) and candidateKey = "e06689e4b27a67f3b164260f3c773445fec34755e6825bfd10d14a54bedda1eb" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e093c645c903(fc) and candidateKey = "e093c645c903ca1117fc128e13b1e2a0426028201378805a903817fdefa33064" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e1ac4a85fa37(fc) and candidateKey = "e1ac4a85fa377c181c7f1ec1e8e490d0d7fecdc95ee8bdb6215e2a9da56935fe" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e220f37c2138(fc) and candidateKey = "e220f37c21381abd1422811cfcb6f01c4b45ca697807727fa0c105c5689efb35" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e2bb3f4655a6(fc) and candidateKey = "e2bb3f4655a65569e498d4121b9dbb4217efcfff9f0aabcf7d685078f85023b1" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e2c0a09c9e70(fc) and candidateKey = "e2c0a09c9e7022356b215adba7a7422c1c0c036557dcbd615a58995ec5e001ba" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e3013011d0de(fc) and candidateKey = "e3013011d0de6763fa4d6059b61f6a5f8b354467ffefc8703b6c25e5f07ef6bd" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e36e845d0c8b(fc) and candidateKey = "e36e845d0c8b5df91270d351392656e7af0791e0ebd4f3e9b058555ee0c2e9c6" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e3d0d602b7d9(fc) and candidateKey = "e3d0d602b7d95c081219c5c03a1c1b91a05a2bfb2a1aa02f1c5d1c246f0bbc4d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e4216962d2cf(fc) and candidateKey = "e4216962d2cf402b02dc6a0f034ce81157fd487757c3f3c8ded3286b9434bead" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e43b32be264d(fc) and candidateKey = "e43b32be264dcf261642a805477819bcb0925520be148fd104e7ef152df7a7e5" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e446330d855d(fc) and candidateKey = "e446330d855d512c4b01b62ddd116234010f037eb023f3135b4447a1e4ff3859" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e447d3e5e989(fc) and candidateKey = "e447d3e5e9891941129088a5fd48f91891e24c82b7a83be4984cc8f178462a97" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_e45b3e3bc068(fc) and candidateKey = "e45b3e3bc0685fc8398d3daf7eaee064b6f507504cd154b663d540531cb55626" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_e55da18084d1(fc) and candidateKey = "e55da18084d19a8f13e71c5eefebdca7d94591d8f9b7210c977f0bf51ea379e5" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_e568992eddaa(fc) and candidateKey = "e568992eddaa9c8e968b46715b68898c78a10b9a7c2b66f711ba58757e9b9620" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_e6e5f137a710(fc) and candidateKey = "e6e5f137a7105836158e3c36ed58f2b23d43da4acc2f0425878147764e9ee10b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e75eea6a70ec(fc) and candidateKey = "e75eea6a70ecd4dae276ba482ac99e15c47f62f21dbb9b128486ebcf84c3f0f3" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_e7841fb58457(fc) and candidateKey = "e7841fb58457583e98ba0e8d3544d60bbee49c6f59f1bf2b9dcc2aec59bdd04a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e7c4f8095080(fc) and candidateKey = "e7c4f8095080f740392059f9fc6964463c0b1533f425356d6a4dd2b45a184ad6" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e8ee47848270(fc) and candidateKey = "e8ee47848270fb82ec353276a0d5618071f594c43375934b978f38236fe5383f" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e9791820de2a(fc) and candidateKey = "e9791820de2a99893f28bbe048566671a12d415e7252fdf6f8d96f6a746c93b2" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_e9ecab692c11(fc) and candidateKey = "e9ecab692c116bd4a4a0ed8973f6b1fb429fcd496ad0aa8ad17aa8385b994e17" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ea08c07f65f6(fc) and candidateKey = "ea08c07f65f655684ca9f9a028811fd6e9a827c144a4f4792bc9865047576a54" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ea682a4bb962(fc) and candidateKey = "ea682a4bb962921f60c5fbb1ffdfc83b0cd9246c8b72dcee49c20a33298136aa" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_eabb5026e034(fc) and candidateKey = "eabb5026e034f37495c7bdaadfde9c6ad4f4072d13ca6b49ba90b6ba3b8e5d5b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ec72973956b6(fc) and candidateKey = "ec72973956b64bba0c1aa0493d72e5d120ead5b5ccb02ab5d867bac38fbb2545" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_eca072fd401d(fc) and candidateKey = "eca072fd401d8b48b6f530da7abd672877958b7e15d5c7246ad8f78897583d07" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_eca43506ecfa(fc) and candidateKey = "eca43506ecfa8b3f2231843a1d6a7cb61ca3d009e5385d736d55a87a6c8efe9c" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ed542e34e261(fc) and candidateKey = "ed542e34e26193e20c5105d80e169ff3fda2582a513e600110f8537c37bf661c" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_ed62a8c0d9cb(fc) and candidateKey = "ed62a8c0d9cb3360047036bf6b5c7e1eac177c280557be5bee4b3f2a0b90c59b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_edad843c5173(fc) and candidateKey = "edad843c517304d011c49c3e1ae5dcfabeb0c157619807f142b0c333d01095c7" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_ee8ca0eb30e9(fc) and candidateKey = "ee8ca0eb30e97ab98a90de37ed20362e5828b2b93ee47ef09d714b3b10792238" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_eeb9143fe84c(fc) and candidateKey = "eeb9143fe84c7a52efdb80d4bf112a28629a448cacef642c056fd9c823d5190d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_eec0d899a8a1(fc) and candidateKey = "eec0d899a8a1f48dae6e8ac3036a3ac9eeab1dfd1e49c6de30937c7f6fd99ea9" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_eeddd0d30834(fc) and candidateKey = "eeddd0d308342022c9180cb6442a071f30c47ad3aa5f7e30559e98bedb31b410" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_efa221e784be(fc) and candidateKey = "efa221e784be565dfef4c1b358e87e01901c02327ef0f1b2ff194c2ec56401be" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_f05eb1b6a910(fc) and candidateKey = "f05eb1b6a910aecf8735b08cdb6ae933492dc90f000aef98c07e48950e790923" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f0e5006a913c(fc) and candidateKey = "f0e5006a913caa45654429869d9523e08629ae64acad500baa0673ab5c6323d9" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f0e5f5f37ce4(fc) and candidateKey = "f0e5f5f37ce4f52ced34d4b72e1f733469ebbda24a6cde82874dca5752816158" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f1090778e3ab(fc) and candidateKey = "f1090778e3ab54abe21994c871b91c9b146294027b059f337b7b8796d059adcc" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f20731eb37e4(fc) and candidateKey = "f20731eb37e4255e3247359c7f323ea1070791c3c2cbf39a2ac70227c9b01517" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f237d39b0666(fc) and candidateKey = "f237d39b06663eaf4b228e68ca6dfadc68db0cbb5052f9955042718ea7f9d3ec" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_f26b04c610f5(fc) and candidateKey = "f26b04c610f5452f90e1e41742d82022d9abc16e34d632bcf25b1ad3183118e3" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_f3dc8fe4afba(fc) and candidateKey = "f3dc8fe4afbad8f650cbbe1440f9ba55be6a3c05945cad2c470c37c22f310598" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f480d0683eb2(fc) and candidateKey = "f480d0683eb21dc778e65dc486e8fbebec5b3a421c7ab5f462616886c3c7bc88" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_f4b6e9bf40ae(fc) and candidateKey = "f4b6e9bf40ae39a03b7aa3afb0e12211d12500d815a0b56507c4ff041f8b41ef" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f52bb6e41828(fc) and candidateKey = "f52bb6e41828b254b7298173d06ce757204d8c4eb90be672d27b4701efd52e20" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f5b6d98855d3(fc) and candidateKey = "f5b6d98855d3709bf5793483aa7072a782a5d69081e790a44b34704e83b4c338" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f5ee058f41e8(fc) and candidateKey = "f5ee058f41e869541df479bcb3dc2d02cde714938503e8db5be1d878af8c2efa" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f64aa341c75c(fc) and candidateKey = "f64aa341c75c797356ab38e5829a4345c75b8cc768669936b1310731cfea5617" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f66f6f6de789(fc) and candidateKey = "f66f6f6de7892650277b0654de656338f784af8d5b56899a3054350c4a65025e" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_f684e6709474(fc) and candidateKey = "f684e6709474a12a1cd41ea39bbabf77627ab28a219bcf55118b6771c3c45048" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f6cf5b77e43e(fc) and candidateKey = "f6cf5b77e43ed1e28901587a7ab57888ad1679becc0ea6b67ccdb750aa5dcbee" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f6d481651905(fc) and candidateKey = "f6d4816519052545ada986c29f16df8a00d5e43bb9f62490cb057de0700d2f29" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_f6d8696a52a3(fc) and candidateKey = "f6d8696a52a351d405a52da85e2249aa10edd9ba697b6e99226543816d44e318" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f7ae34db028c(fc) and candidateKey = "f7ae34db028c7127bfdf331f791cc72543e3a1c1ac8da78ba0c4312ed3ff1dc0" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f7bb3f1b0068(fc) and candidateKey = "f7bb3f1b00681cbcbf8d552a105567ebeb828674e64acb9d006356d90cd588be" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f7c5607e34c2(fc) and candidateKey = "f7c5607e34c24ff1441229a175955ec84de33c87dd984dfa402a88fb3e4fc3ca" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f8881bffb6b0(fc) and candidateKey = "f8881bffb6b0b42f4e7173b4b1172cb19960c23eb212d0d123c4a58305e2c4e0" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f895701a49ae(fc) and candidateKey = "f895701a49ae2afacb1d6d3332cc05295b5522db1c0d8bf977eaa17a04b49d5a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f906ab5abc7d(fc) and candidateKey = "f906ab5abc7d267f8014ce83a5b41d3218a0d085c18a9d35f4357fca8c64c98d" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_f99434e839ab(fc) and candidateKey = "f99434e839ab25ca3ffccdb3a3cc92aced30084fd69e3f29447885dd067f5c06" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_f9b2091ebe07(fc) and candidateKey = "f9b2091ebe077f9a52ef7e095624d30f5c2ccde6fe46138f53a91a05dc374d75" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_fa1bf5f43c88(fc) and candidateKey = "fa1bf5f43c88f3b65f91945d119bef1a531ed1f5a04a722506cd4ac0aa203379" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_fad810e3360e(fc) and candidateKey = "fad810e3360ee00e923d865991006ef07a4b4490e724b8d7b440c8f68cbedf21" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_fb37b6bce038(fc) and candidateKey = "fb37b6bce0382e7724684c817ccf9a7748f9d857976c00d176d16901d5065abc" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_fb89aef63d0d(fc) and candidateKey = "fb89aef63d0d414bbd600c1fdd0b84beed0b727afffce61623f7e96d5bdfb96b" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_fcd0ce0def18(fc) and candidateKey = "fcd0ce0def187222f7a21e244e5d7bac4ded28ed306e4ee3b9d25817faede0e3" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_fcf9f880515b(fc) and candidateKey = "fcf9f880515b0e705b35312541c8358348bd6a5feb297598a6b1bac373d71b6b" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_fd0fd381cc3b(fc) and candidateKey = "fd0fd381cc3b3f5ea813f32aa9d234a49d9e5e4b3048fe86b43e1bfdd27abe13" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_fd190548c214(fc) and candidateKey = "fd190548c214084c0ecee9819b927767bf69bb17a1dc366d1f62238577bdf694" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_fd9f2b298cff(fc) and candidateKey = "fd9f2b298cff47b5b11aa893ebe541b875544143e4124b8bbc8d3a55ea8b7346" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_fe4b1b525fc2(fc) and candidateKey = "fe4b1b525fc2f892b2595c381fed3762e493f01beb7cdb7e2c6dbc38ec52ef53" and candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" or
  matchesCandidate_feaf7e3d2654(fc) and candidateKey = "feaf7e3d26545757418ba544786da7a6b4281ad231d12a7eced054e6f6c04f63" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ff547eedc55e(fc) and candidateKey = "ff547eedc55e84e05a10557c2b67dc3640a0b7ae2548b00543ec025d143f3058" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ffc6922b73a2(fc) and candidateKey = "ffc6922b73a28177d6600e7b7eaa524e33e4abb405d68baae148c213c019460a" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP" or
  matchesCandidate_ffc8141be6ec(fc) and candidateKey = "ffc8141be6ec48fa8a38b5d6a5d06818a83fe25bf15d5b1fdb623854c1f5d8f9" and candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and reasonCode = "SOURCE_KEEP"
}
