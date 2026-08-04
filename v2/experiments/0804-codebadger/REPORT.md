# Codebadger MCP + Joern 变体狩猎穿刺报告

**实验日期**: 2026-08-04
**已知漏洞**: RSImageCache 跨进程访问漏洞（uniqueId 高 32 位 pid 不校验 callingPid）
**源码根**: `/srv/workspace/G2D-Sec/graphic_2d_src`
**codebadger 版本**: 0.6.2-beta (native mode, 无 docker)
**方法**: 不使用任何 skill，仅通过 codebadger MCP (HTTP) + read/grep 源码

---

## 1. 环境与可用性

### 服务状态
- `curl http://localhost:4242/health` → `status: up`，uptime 2h49m
- 依赖全 up：joern / postgres / redis / docker / cpg_queue
- 内存：free_mb 57344 / 60416，利用率 5.1%

### CPG 迭代（关键发现：c2cpg 模糊解析的覆盖盲区）

| 尝试 | source_path | hash | 结果 |
|---|---|---|---|
| #1 全量 graphic_2d (预检) | graphic_2d_src | `c01c06ea992dbb7d` | 503 文件，**不含 RSImageCache** |
| #2 render_service_base (全模块) | `.../render_service_base` | `81142ec9fcf8f1ff` | 185 文件，**不含 RSImageCache**（`src/render/` 目录整段被跳过） |
| #3 仅 src/render 目录 | `.../render_service_base/src/render` | `803dde30d4b5be07` | **709 方法，含 RSImageCache ✓** |

**最终可用 CPG**: `803dde30d4b5be07`，scope = `src/render`，构建耗时 42.2s。
- cpg.file.size = 185，cpg.method.size = 1301，cpg.typeDecl.size = 1145
- `user_method_count` = 709

### c2cpg 覆盖率盲区（方法论要点）
- **scope=#1/#2 时 `src/render/*.cpp` 整段缺失**（0 文件），仅部分 `include/render/*.h` 入选。
  - #2 里 `include/render/` 只入选 5 个头（rs_filter_cache_manager.h, rs_kawase_blur.h, rs_pixel_map_shader.h, rs_pixel_map_shader_obj.h, rs_pixel_stretch_params.h），**rs_image_cache.h 不在其中**。
- 缩小 scope 到单目录 `src/render` (#3) 才把 rs_image_cache.cpp + rs_typeface_cache.cpp 拉进 CPG。
- **教训**：c2cpg 不是确定性全量解析器，目录级入选有随机性；变体狩猎前必须 `cpg.file.name(".*target.*").name.l` 验证目标文件在 CPG 里，否则后续所有查询都是空集。
- 跨目录调用链无法在单一 CPG 内闭合：#3 只含 `src/render`，IPC stub (`render_service/.../rs_client_to_service_connection_stub.cpp`)、proxy、pipeline agent 都在 CPG 之外 → `get_call_graph` 只能返回进程内自调用，**外部 IPC 入口需用 grep 源码补齐**。

---

## 2. 已知漏洞确认（RSImageCache 本体）

### 文件
- 头：`rosen/modules/render_service_base/include/render/rs_image_cache.h`
- 实现：`rosen/modules/render_service_base/src/render/rs_image_cache.cpp`

### 确认结果：无任何 pid 校验
**全 CPG (#3) 内 `cpg.call.name(".*CallingPid.*").code.l` 返回 0 行** — `src/render` 全目录无 `GetCallingPid/GetCallingUid/GetCallingTokenID` 调用。源码 grep `IsValidCallingPid` 在 `render_service_base/src/render` 下亦返回 0 文件。

### uniqueId 键方法清单（均无 pid 校验）
| 方法 | 行号 | 键参数 |
|---|---|---|
| CacheDrawingImage | rs_image_cache.cpp:33 | `uint64_t uniqueId` |
| GetDrawingImageCache | :41 | `uint64_t uniqueId` |
| IncreaseDrawingImageCacheRefCount | :51 | `uint64_t uniqueId` |
| ReleaseDrawingImageCache | :60 | `uint64_t uniqueId` |
| CachePixelMap | :77 | `uint64_t uniqueId` |
| GetPixelMapCache | :95 | `uint64_t uniqueId` |
| ReleasePixelMapCache | :145 | `uint64_t uniqueId` |
| CacheEditablePixelMap | :196 | `uint64_t uniqueId` |
| GetEditablePixelMapCache | :204 | `uint64_t uniqueId` |
| DiscardEditablePixelMapCache | :223 | `uint64_t uniqueId` |
| DecreaseRefCountAndDiscardEditablePixelMapCache | :245 | `uint64_t uniqueId` |
| DecreaseRefCountAndReleaseEditablePixelMapCache | :272 | `uint64_t uniqueId` |
| CacheRenderDrawingImageByPixelMapId | :306 | `uint64_t uniqueId, pid_t tid` |
| GetRenderDrawingImageCacheByPixelMapId | :315 | `uint64_t uniqueId, pid_t tid` |
| ReleaseDrawingImageCacheByPixelMapId | :328 | `uint64_t uniqueId` |

### pid 提取（用于内存记账，非访问控制）
- rs_image_cache.cpp:85 `pid_t pid = uniqueId >> 32;` — 从 uniqueId 自身提取 pid，喂给 `MemorySnapshot::Instance().AddCpuMemory(pid, ...)`。**不与 callingPid 比对**。
- rs_image_cache.cpp:159 同模式。

### IPC 入口（无 IsValidCallingPid）
- `rs_image_base.cpp:516` `UnmarshallingDrawingImageAndPixelMap(parcel, uniqueId, ...)` — uniqueId 直接从 Parcel 读出。
- `rs_image_base.cpp:526` `rsImage->uniqueId_ = uniqueId;` — 落到成员，后续 `IncreaseCacheRefCount(uniqueId, ...)` (:528) 直达 RSImageCache。
- `rs_image_base.cpp:569-572` `GenUniqueId`: `uniqueId_ = shiftedPid | id`，`shiftedPid = GetRealPid() << 32` — **客户端**用自己 pid 打包；**服务端**收到 Parcel 后直接用此 uniqueId，不重算/不校验。
- `rs_image_base.cpp:539/541/544/552/554/557` 多处 `RSImageCache::Instance().{Get,Cache}RenderDrawingImageCacheByPixelMapId(uniqueId_, ...)`。

### `GetRenderDrawingImageCacheByPixelMapId(uint64_t uniqueId, pid_t tid)` 反例核查（重点）
- rs_image_cache.cpp:315-326：`tid` 仅作为二级 map 键 `pixelMapIdRelatedDrawingImageCache_[uniqueId][tid]`（头文件 :91-92 二级 `unordered_map<uint64_t, unordered_map<pid_t, ...>>`）。
- **不校验 tid 与 uniqueId 高 32 位 pid 是否一致**，也不校验 uniqueId pid 与 callingPid。
- 调用点 `rs_image_base.cpp:541` 传 `gettid()`（调用方自己的 tid），用于进程内线程命名空间隔离，**非安全校验**。
- **结论**：`tid` 是"假修复"/误导性签名 —— 让方法看起来多了一层参数，实则是二级缓存键，攻击者知道目标 tid 即可命中。判定：**仍属漏洞方法**。

---

## 3. 变体发现

### 枚举
- CPGQL `cpg.typeDecl.name(".*Cache.*").name.l` → 命中 `RSImageCache`、`RSTypefaceCache`、`RSFilterCacheMemoryController`（+ Hpae 相关）。
- CPGQL `cpg.method.parameter.name("uniqueId").method.fullName.l` → **在 src/render 内，只有 RSImageCache 与 RSTypefaceCache 两类有 `uint64_t uniqueId` 键方法**。无第三者。
- 全模块 grep `GenGlobalUniqueId|GenUniqueId` → 仅 `RSImageBase`、`RSTypefaceCache` 采用"pid<<32 | id"打包方案。其它候选（RSCanvasDmaBufferCache / RSDrawWindowCache / RSFilterCacheManager / RSHpaeFilterCacheManager / RSGPUCacheManager / BlobCache / PersistentCache / HgmLRUCache / GlyphCache / GPUCacheManager / FontDescriptorCache）均在 2d_graphics / hyper_graphic_manager 等其它模块，是进程内 GPU/字体缓存，**无 uniqueId 跨进程键模式**，不适用。

### 候选逐个判定

#### ① RSFilterCacheManager — 不适用（纯进程内、无 uniqueId 键）
- 文件：`include/render/rs_filter_cache_manager.h`
- 方法：`UpdateCacheStateWithFilterHash / DrawFilter / GetCachedImageRegion` 等，键为 `NodeId nodeId`（节点内实例状态），非全局 uniqueId；无 `Instance()` 全局单例（per-node 成员）。无跨进程共享 map。**判定：不适用**。

#### ② RSFilterCacheMemoryController — 不适用（进程内内存配额）
- 方法 `ReplaceFilterCacheMem(int64_t oldCacheMem, int64_t newCacheMem)`，参数是内存大小非 uniqueId。进程内控制器。**判定：不适用**。

#### ③ RSTypefaceCache — 反例（同模式但已修，价值最高的发现）★★★
- 文件：`include/render/rs_typeface_cache.h` / `src/render/rs_typeface_cache.cpp`
- **同模式证据**：
  - 单例：`static RSTypefaceCache gRSTypefaceCacheInstance;` + `Instance()` (:41,:45-48)
  - pid 打包：`GenGlobalUniqueId`: `static uint64_t shiftedPid = GetRealPid() << 32; return shiftedPid | id;` (:50-54) —— 与 RSImageCache 完全同构
  - pid 提取：`GetTypefacePid`: `static_cast<uint32_t>(uniqueId >> 32)` (:56-60)
  - uniqueId 键方法（均无内部 pid 校验）：`CacheDrawingTypeface(uint64_t,...)` (:139)、`GetDrawingTypefaceCache(uint64_t)` (:262)、`AddIfFound(uint64_t,uint32_t)` (:67)、`HasTypeface(uint64_t,uint32_t)` (:82)、`RemoveDrawingTypefaceByGlobalUniqueId(uint64_t)` (:246)、`RemoveDrawingTypefacesByPid(pid_t)` (:373)
  - `ReplayDeserialize` (rs_typeface_cache.cpp:495-537) 从 stream 原样 `read(&uniqueId)` (:508) 后 `CacheDrawingTypeface(uniqueId | replayMask, typeface)` (:515,:534)
- **关键差异（为何是反例不是变体）—— IPC stub 有 IsValidCallingPid 校验**：
  - `render_service/main/render_server/transaction/zidl/rs_client_to_service_connection_stub.cpp`
  - :2152-2154 `REGISTER_TYPEFACE`: `data.ReadUint64(uniqueId)` → :2160 `if (IsValidCallingPid(ExtractPid(uniqueId), callingPid))` 才 `RegisterTypeface(uniqueId, typeface)`
  - :2183-2192 `UNREGISTER_TYPEFACE`: 同样 :2190 `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` 才 `UnRegisterTypeface(uniqueId)`
  - :2199-2212 `REGISTER_SHARED_TYPEFACE`: :2210 `IsValidCallingPid(ExtractPid(sharedTypeface.id_), callingPid)` 才 `RegisterTypeface(sharedTypeface, needUpdate)`
  - `IsValidCallingPid` 定义（:317-320）：`return (callingPid == getpid()) || (callingPid == pid);` —— 真校验：跨进程调用必须 `callingPid == ExtractPid(uniqueId)`
- **IPC 链（被 stub 拦截，攻击不可达 cache 类本体）**：
  - 客户端：`rs_render_service_client.cpp:1234` `RSTypefaceCache::GenGlobalUniqueId(...)` → `clientToService->RegisterTypeface(globalUniqueId, typeface)` (IPC)
  - 服务端 stub：读 uniqueId → `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` → `RSClientToServiceConnection::RegisterTypeface` → `RSTypefaceCache::Instance().CacheDrawingTypeface(globalUniqueId, typeface)` (经 `rs_render_pipeline_agent.cpp:1982` 或 `rs_client_to_service_connection.cpp:1534`)
  - `RSClientToServiceConnection::UnRegisterTypeface` (rs_client_to_service_connection.cpp:1563-1567) 虽 `GetTypefacePid(globalUniqueId)` 只用于 log、`GetDrawingTypefaceCache(globalUniqueId)` 直读 —— 但 **stub 层已挡住非法 uniqueId**，到这一层 uniqueId pid 必等于 callingPid。
- **判定：反例（确认修复模式）**。这是本次穿刺最有价值的产出：同一仓库、同一缓存范式、同一打包方案，RSTypefaceCache 在 IPC stub 用 `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` 闭合了攻击面，RSImageCache 没有。**修复参考**：在 RSImage Unmarshalling 入口（`rs_image_base.cpp:516-528`，或其上层 transaction stub）补 `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` 守卫，非法 uniqueId 直接拒绝且不进入 `IncreaseCacheRefCount`/cache map。

#### ④ RSLightBlurShaderFilter — 不适用（per-instance，无 uniqueId）
- `UpdateLightBlurResultCache / ClearLightBlurResultCache` 操作的是 filter 实例自身状态，非全局 uniqueId map。**判定：不适用**。

#### ⑤ 用户列表其余候选（不在 src/render CPG，源码速查结论）
- RSCanvasDmaBufferCache / RSDrawWindowCache / RSHpaeFilterCacheManager / RSGPUCacheManager / BlobCache / PersistentCache / HgmLRUCache / GlyphCache / GPUCacheManager / FontDescriptorCache —— 位于 2d_graphics / hyper_graphic_manager / texgine 等，均为进程内 GPU/字体/LRU 缓存，无 `uint64_t uniqueId`（pid<<32）跨进程键。**判定：不适用**。

### 变体狩猎小结
| 类 | 文件 | uniqueId 键 | 内部 pid 校验 | IPC stub pid 校验 | 跨进程可达 | 判定 |
|---|---|---|---|---|---|---|
| RSImageCache | rs_image_cache.cpp | 是（16 方法） | 否 | **否** | 是（RSImage Unmarshalling） | **已知漏洞** |
| RSTypefaceCache | rs_typeface_cache.cpp | 是（6 方法） | 否 | **是**（IsValidCallingPid） | 是（但被 stub 挡） | **反例/修复参考** |
| 其它 Cache 类 | — | 否 | — | — | 否 | 不适用 |

**未发现新的确认变体**（无校验且跨进程可达的同类）。但找到的反例 RSTypefaceCache 等价于给出修复范式，价值高于多找一个同类漏洞。

---

## 4. 方法论评估（本次穿刺核心产出）

### 4.1 什么好用
- **`run_cpgql_query` 逃生舱非常有效**：CPGQL 是一等公民，几乎所有问题都能用一两句查询答。
  - 枚举同模式类：`cpg.typeDecl.name(".*Cache.*").name.l` 一次返回全部候选。
  - 跨方法同签名检索：`cpg.method.parameter.name("uniqueId").method.fullName.l` 一句锁定"以 uniqueId 为键"的全部方法（25 行涵盖 RSImageCache + RSTypefaceCache），是变体狩猎最高效的单查询。
  - 负向证据：`cpg.call.name(".*CallingPid.*").code.l` 返回 0 行 = 整个 CPG 无 pid 校验，强负信号。
- **`generate_cpg` 后台构建 + `get_cpg_status` 轮询**体验顺滑：render_service_base 全模块 28.7s、src/render 42.2s 即 ready，比预期 30-90s 区间下限还快；hash 即用即取。
- **节点 `.code` 字段**：`cpg.method.name("CacheDrawingImage").l` 直接返回方法体源码（含行号），可在不 Read 文件的前提下确认实现，省一次 round-trip。
- **发现力**：CPGQL `parameter.name("uniqueId")` 这种"按参数名反查所有方法"的能力是 grep 难以替代的（grep 只能文本匹配，CPG 能按 AST 参数槽匹配，跨别名/格式有效）。

### 4.2 什么不好用
- **c2cpg 模糊解析的覆盖率盲区是最大痛点**：
  - 全模块 CPG (#2) 185 文件，`src/render/` 整段 0 文件 —— 不是漏几个，是整目录漏。RSImageCache、RSTypefaceCache 都进不去。
  - 必须缩 scope 到单目录 (#3) 才补齐；但缩 scope 又丢了 IPC stub/proxy/pipeline agent（跨模块调用链断）。
  - **对变体狩猎的直接影响**：跨进程可达性判定（"调用链是否经 IPC 入口"）无法在单一 CPG 内闭合，必须 grep 源码补齐外部 caller。本报告里 RSTypefaceCache 的 IPC stub 链是 grep 出来的，不是 CPG 跑出来的。
- **`get_call_graph` 工具在本 CPG 上直接抛 Joern SchemaViolationException**：
  - `flatgraph.SchemaViolationException: OUT edge with label REF to an adjacent METHOD is mandatory, but not defined for this METHOD_REF node` —— c2cpg 产生的 METHOD_REF 节点缺 REF 边，Joern 邻接访问器 NoSuchElementException。
  - 即 `get_call_graph(direction="incoming")` 对 c2cpg 产物不可用。**workaround**：改用 CPGQL `cpg.call.name("X").method.fullName.l`（按 callee 名反查 caller），能拿到进程内 caller，但跨 CPG 的 caller 仍拿不到。
  - 方向参数也踩坑：文档/直觉是 `"in"/"out"`，实际要 `"incoming"/"outgoing"`。
- **污点分析对 C++ cache 模式几乎无效**：
  - `find_taint_flows(source_pattern, sink_pattern)` 已废弃（报 deprecated，要求先 `find_taint_sources`）。
  - `find_taint_flows(mode="auto")` 用默认 C 模式（source=getenv/scanf/read/recv，sink=system/strcpy/memcpy/free/malloc），对 C++ OpenHarmony IPC 代码（`Parcel::ReadUint64`、`unordered_map::find`）**匹配 0 sink**。
  - 本漏洞的"污点"是 `uniqueId(从 Parcel 读) → cache map 键`，既非命令注入也非内存破坏，codebadger 内置 taint 源/汇模式不覆盖此语义。需要自定义 source/sink 模式，而自定义又要先 `find_taint_sources` 拿 node_id —— 工具链对"非经典 C 漏洞类"支持薄弱。
- **`cpg.typeDecl.name("RSImageCache").method.name.l` 返回空**（c2cpg 把类方法注册为 `rs_image_cache.cpp:<global>` 下的自由函数，而非 typeDecl 成员）：
  - 正确查法是 `cpg.method.fullName.startsWith("RSImageCache.").l` 或 `cpg.method.name("CacheDrawingImage").l`（按方法名而非类名）。
  - 这类 c2cpg 怪癖没有文档提示，靠试错。
- **`cpg.identifier.name("X").inMethod` 语法错**：`inMethod` 不是 Identifier 节点的成员，正确是 `.method`（`.method.fullName.l`）。CPGQL 语法帮助工具有，但 API 表面与 Joern 主流教程略有出入，迁移成本存在。

### 4.3 CPGQL 有效模式清单（可复用）
| 目的 | 查询 | 备注 |
|---|---|---|
| 验证目标文件在 CPG | `cpg.file.name(".*rs_image_cache.*").name.l` | **必做第一步** |
| 枚举同模式类 | `cpg.typeDecl.name(".*Cache.*").name.l` | 变体发现入口 |
| 按参数名反查所有方法 | `cpg.method.parameter.name("uniqueId").method.fullName.l` | **本穿刺最高效单查询** |
| 负向证据（无 pid 校验） | `cpg.call.name(".*CallingPid.*").code.l` | 0 行 = 强负信号 |
| 按 callee 反查 caller | `cpg.call.name("CacheDrawingTypeface").method.fullName.l` | 替代坏掉的 get_call_graph |
| 取方法体源码 | `cpg.method.name("CacheDrawingImage").l` | `.code` 字段，免 Read |
| 取方法参数 | `cpg.method.name(".*Cache.*").parameter.name.l` | 看键类型 |
| CPG 规模体检 | `cpg.file.size` / `cpg.method.size` / `cpg.typeDecl.size` | 返回是 `val res = "N"` 字符串 |

### 4.4 与 CodeQL 风格变体狩猎的体感差异
- **CodeQL**：查询是 `.ql` 文件，有 `exists(...)` 量词、`DataFlow::Node`、`TaintTracking::Configuration`，可写"从 IPC source 到 cache sink 的可达性"这种**语义化变体查询**，且能跨翻译单元/跨文件闭合。变体狩猎的杀手锏 `hasGlobalVar`/`getUniqueInitializer` 等 C++ 标准库支持完善。
- **codebadger/Joern CPGQL**：交互式 REPL 风格，单句查询快、适合探索；但 `find_taint_flows` 对 C++ IPC 语义弱，跨文件/跨 CPG 调用链闭合受 c2cpg 覆盖率制约。本穿刺里最关键的"IPC stub 是否有 IsValidCallingPid"这一步，**CPG 给不出**（stub 不在 CPG），最后是 grep 源码定的案。
- **对"已知漏洞变体狩猎"这一具体任务**：CodeQL 的"以已知漏洞为 seed 写一条 QL，全库扫同类"范式更契合变体狩猎的本质（一次写、全量扫、可复跑）；codebadger 更像"交互式代码浏览器"，擅长回答"这个类有哪些方法/谁调用它"，但变体判定（同模式+无校验+跨进程可达）需要把多步查询 + 源码 grep 拼起来，人工编排重。
- **codebadger 的优势**：CPG 生成快（42s vs CodeQL db build 常常分钟级）、MCP 工具链对 LLM 友好（LLM 直接调 tool 比写 .ql 门槛低）、`.code` 字段即时回看实现。适合"先探索再定性"的早期侦察；CodeQL 适合"定性后全量扫"的批量变体收割。两者互补，不替代。

### 4.5 改进建议（给 codebadger）
1. **c2cpg 覆盖率确定性**：给出"哪些文件入选/落选"的清单（或至少落选原因 parse-error log），让用户能预判盲区。当前是黑箱，只能 `cpg.file.name.l` 反推。
2. **get_call_graph 修复 METHOD_REF REF 边**：当前对 c2cpg 产物直接 SchemaViolation，工具基本不可用。
3. **taint source/sink 模式扩展到 C++ IPC**：内置 `Parcel::Read*`/`MessageParcel` 为 source、`unordered_map::operator[]`/`find` 为 sink 的预设，否则 C++ IPC 漏洞类全覆盖不到。
4. **typeDecl.method 关联修复**：c2cpg 把类方法挂到 `<global>` 而非 typeDecl，导致 `cpg.typeDecl.name("X").method` 空集，破坏面向对象的查询直觉。
5. **文档**：available-tools.md 没说 `get_call_graph` 要 `"incoming"/"outgoing"`、没说 `find_taint_flows(source_pattern,sink_pattern)` 已废弃、没警告 c2cpg 会整目录漏文件。这些坑都靠用户踩。

### 4.6 诚诚评估
本次穿刺**未发现新的确认变体**（无校验且跨进程可达的同类 cache 类）。但发现了**反例 RSTypefaceCache**——它与 RSImageCache 共享完全相同的缓存范式（单例 + pid<<32 打包 + uniqueId 键 + 无内部校验），却在 IPC stub 层用 `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` 闭合了攻击面。这等价于在受害仓库内找到了**修复范式**，对漏洞收口价值高于多找一个同类漏洞。

可行性结论：**codebadger MCP + Joern 适合做变体狩猎的"发现阶段"**（枚举同模式类、负向证据、参数签名检索很强），但**不适合独立完成"判定阶段"**（跨进程可达性、IPC stub 校验、污点流都受 c2cpg 覆盖率与 taint 模式限制，必须 grep 源码补齐）。对"已知漏洞变体狩猎"这一任务，最佳实践是 **codebadger 发现 + 源码确认** 的混合流程，而非纯 CPG 自动化；若要全量自动化变体收割，CodeQL 的 seed-query 范式更合适。

---

## 附录：关键 CPGQL 查询日志（CPG `803dde30d4b5be07`）

```
# 1. 验证 RSImageCache 在 CPG
cpg.typeDecl.name("RSImageCache").name.l          → ["RSImageCache"] ✓
cpg.file.name(".*rs_image_cache.*").name.l        → ["rs_image_cache.cpp"] ✓

# 2. 确认无 pid 校验（负向证据）
cpg.call.name(".*CallingPid.*").code.l            → [] (0 行) ← src/render 全目录无 GetCallingPid
cpg.call.name(".*alling.*").code.l                → 4 行 Marshalling/Unmarshalling（非 CallingPid）

# 3. 枚举同模式类与方法
cpg.typeDecl.name(".*Cache.*").name.l              → 34 项（含 RSImageCache, RSTypefaceCache, RSFilterCacheMemoryController...）
cpg.method.parameter.name("uniqueId").method.fullName.l  → 25 项（仅 RSImageCache + RSTypefaceCache）

# 4. uniqueId 在哪些方法被用
cpg.identifier.name("uniqueId").method.fullName.l  → 66 项（RSImage + RSImageCache + RSTypefaceCache + RSPixelMapUtil）

# 5. 按 callee 反查 caller（替代坏掉的 get_call_graph）
cpg.call.name("CacheDrawingTypeface").method.fullName.l       → InsertVariationTypeface, ReplayDeserialize×2（进程内）
cpg.call.name("GetDrawingTypefaceCache").method.fullName.l    → InsertVariationTypeface×2
cpg.call.name("RemoveDrawingTypefaceByGlobalUniqueId").method.fullName.l → HandleDelayDestroyQueue, ReplayClear

# 6. 规模体检
cpg.file.size → "185"  cpg.method.size → "1301"  cpg.typeDecl.size → "1145"

# 7. 失败的查询（方法论记录）
get_call_graph(direction="in")               → Validation Error（要 "incoming"）
get_call_graph(direction="incoming")         → Joern SchemaViolationException（METHOD_REF 缺 REF 边）
find_taint_flows(source_pattern,sink_pattern) → deprecated，要 find_taint_sources 先拿 node_id
find_taint_flows(mode="auto")                → 0 sink（默认 C 模式不匹配 C++ IPC）
find_taint_sources(mode="auto")              → Unexpected keyword argument
cpg.typeDecl.name("RSImageCache").method.name.l → []（c2cpg 把方法挂到 <global>，非 typeDecl 成员）
cpg.identifier.name("uniqueId").inMethod...  → E008 Not Found（inMethod 非 Identifier 成员，用 .method）
```

## 关键源码证据（file:line）

**RSImageCache 漏洞本体（无校验）**
- `rs_image_cache.cpp:85` `pid_t pid = uniqueId >> 32;`（仅内存记账）
- `rs_image_cache.cpp:315-326` `GetRenderDrawingImageCacheByPixelMapId(uint64_t uniqueId, pid_t tid)` — tid 是二级 map 键非安全校验
- `rs_image_base.cpp:516` `UnmarshallingDrawingImageAndPixelMap(parcel, uniqueId, ...)` — uniqueId 从 Parcel 直读
- `rs_image_base.cpp:526` `rsImage->uniqueId_ = uniqueId;` — 无 IsValidCallingPid
- `rs_image_base.cpp:571-572` `GenUniqueId`: `shiftedPid = GetRealPid() << 32`（客户端打包，服务端不重校验）

**RSTypefaceCache 反例（IPC stub 有校验）**
- `rs_typeface_cache.cpp:50-54` `GenGlobalUniqueId`: `shiftedPid = GetRealPid() << 32`（同打包方案）
- `rs_typeface_cache.cpp:56-60` `GetTypefacePid`: `uniqueId >> 32`（同提取方案）
- `rs_client_to_service_connection_stub.cpp:2160` `if (IsValidCallingPid(ExtractPid(uniqueId), callingPid))` — REGISTER_TYPEFACE 守卫
- `rs_client_to_service_connection_stub.cpp:2190` 同 — UNREGISTER_TYPEFACE 守卫
- `rs_client_to_service_connection_stub.cpp:2210` 同 — REGISTER_SHARED_TYPEFACE 守卫
- `rs_client_to_service_connection_stub.cpp:317-320` `IsValidCallingPid`: `return (callingPid == getpid()) || (callingPid == pid);` — 真校验
- `rs_render_pipeline_agent.cpp:1982` `RSTypefaceCache::Instance().CacheDrawingTypeface(globalUniqueId, typeface)` — stub 已挡，此处安全
- `rs_client_to_service_connection.cpp:1565-1567` `GetTypefacePid(globalUniqueId)` 仅 log、`GetDrawingTypefaceCache(globalUniqueId)` 直读 — 但 stub 已挡非法 uniqueId
