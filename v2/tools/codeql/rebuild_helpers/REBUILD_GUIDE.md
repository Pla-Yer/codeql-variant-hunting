# CodeQL 数据库重建指南 — graphic_2d (rk3568)

本文件记录在 OpenHarmony `foundation/graphic/graphic_2d` 上构建 CodeQL C/C++
数据库的全过程与可复现步骤，包含本环境特有的坑（cgroup 内存上限、
gn-gen 重复规则缺陷）及已验证的绕过方法。

---

## 0. 路径与工具（本环境）

```bash
OHOS=/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/code
G2D=$OHOS/foundation/graphic/graphic_2d          # CodeQL --source-root
OUT=$OHOS/out/rk3568                              # ninja 构建目录
DB=$OHOS/codeql/graphic_2d_db                     # CodeQL 数据库产物
CQL=/opt/codeql/2.26.1/codeql/codeql               # codeql 可执行
NINJA=$OHOS/prebuilts/build-tools/linux-x86/bin/ninja
GN=$OHOS/prebuilts/build-tools/linux-x86/bin/gn
HELPERS=$OHOS/codeql/rebuild_helpers              # 辅助脚本目录
```

当前产物：`$DB`（约 4.6 GiB），已索引 **1,261,997 行 C++**。

---

## 1. 三条关键约束（必须先理解）

### 1.1 内存上限是 cgroup 48.8 GiB，不是 `free` 显示的 94 GiB

本机跑在 kubepods 容器里，硬上限：

```
$ cat /sys/fs/cgroup/memory/memory.limit_in_bytes
52428800000      # ≈ 48.8 GiB
```

而容器内其它进程（code-server / node / opencode 自身）已占 **~25–33 GiB**
baseline，留给 CodeQL 的只有 **~15–23 GiB**。后果：

| 阶段 | 并行度 | 单slot 峰值 | 结论 |
|---|---|---|---|
| 编译期（clang + extractor）| **-j8** | 重 TU ~7 GiB | 上限；更高会在重 TU 上 OOM-kill 丢 TU |
| TRAP import（java 堆）| **--ram=12288 -j1** | ~12 GiB 堆 | 必须显式限；默认/-j8 会在 100% 内存下死循环 |

> 历史教训：首次用默认 `codeql database create -j 8`（无 `--ram`），import 阶段
> 内存顶死 48.8 GiB，java 反复 page-reclaim 不前进，等同卡死。
> `--ram=4096` 又太小 → CodeQL 内部 OOM。**`--ram=12288` 是验证过的安全值。**

### 1.2 `gn gen` 会生成 ninja 重复规则，阻断一切构建

`out/rk3568` 的 ninja 文件有两类 gn-gen 缺陷（本仓当前模板的已知问题）：

- **自引用 stamp**：`build X: stamp X`（输出=输入，循环），且与产生同一 `X` 的
  action 规则冲突。toolchain.ninja 中约 **273** 处。
- **重复 .o 规则**：不同测试子仓把同一 `.cpp` 编译到同一 `.o` 路径
  （如 `data_share` / `kv_store` / `bundle_framework` 的 fuzzer/unittest）。

ninja 的 loader 在**加载期**检测到「multiple rules generate <out>」就**整体
拒绝启动**——即使你只编译毫不相干的 graphic_2d 也会被挡住。

修复脚本：`$HELPERS/dedup_ninja.pl`（单遍扫描所有 `.ninja` 文件，对每个被
≥2 条规则产生的输出，保留第一条、删除其余 build 边及后续缩进行变量）。
自引用 stamp 与重复 .o **一并**处理。

> 注意：`build.sh`/`hb build` 每次都会重跑 `gn gen`，把冲突带回来。所以
> **CodeQL 构建必须直接调 ninja，不能走 build.sh**（见 §2.4）。

### 1.3 ccache 与增量构建会让 CodeQL 抓空

CodeQL C/C++ 靠**追踪一次真实编译**抽取 TU。若 ninja 觉得「无需编译」
（.o 已存在且比源码新 / ccache 命中），CodeQL 什么都抓不到 → 空 DB。

→ 所以重建时必须**删掉 graphic_2d 的 .o** 强制重编译；cxx 规则直接调
`clang++`（不经 ccache），无缓存干扰。

---

## 2. 重建步骤（验证过的最快路径）

核心思路：**先无 CodeQL 快速把依赖+graphic_2d 全量编译好，再只删
graphic_2d 的 .o，让 CodeQL 只追踪 graphic_2d 的 ~1367 个 TU**。这样跳过
es2panda 等会被丢弃的依赖，把总耗时从 ~3h 压到 ~1h。

### 步骤 0：确认 baseline 内存
```bash
cur=$(cat /sys/fs/cgroup/memory/memory.usage_in_bytes)
echo "used=$(echo "scale=1;$cur/1073741824"|bc)GiB / 48.8 GiB"
# 若 baseline 已 >40 GiB，先停掉容器里不必要的大进程再继续
```

### 步骤 1：若 ninja 文件缺失/陈旧，重生成
```bash
cd $OHOS && $GN gen out/rk3568      # 约 30s；会重新带回复本节冲突
```
（若 `out/rk3568/build.ninja` 已是最新且无源码改动，可跳过。）

### 步骤 2：去除 ninja 重复规则（关键）
```bash
perl $HELPERS/dedup_ninja.pl "$OUT"
# 期望输出形如：duplicate outputs: N / edges removed: N / files rewritten: N
# 验证 loader 能加载：
$NINJA -C "$OUT" -n -j1 graphic_2d >/dev/null 2>&1 && echo "ninja loads OK" \
  || { echo "仍有冲突，检查报错"; $NINJA -C "$OUT" -n -j1 graphic_2d 2>&1 | head; }
```
> 备份在 `$OUT/toolchain.ninja.bak.codeql`（仅手工编辑过时存在）。

### 步骤 3：无 CodeQL 的快速全量构建（含依赖）
```bash
# 直接 ninja，-j16 安全（无 extractor，每 TU ~1-2 GiB）
nohup $NINJA -C "$OUT" -j16 -k0 graphic_2d > /tmp/plain_build.log 2>&1 &
# 监控：grep -oE '\[ *[0-9]+/[0-9]+\] [A-Z]+' /tmp/plain_build.log | tail -1
# 完成标志：最后出现 STAMP .../graphic_2d.stamp
```
~24 分钟。这一步会把依赖（musl/pcre2/arkcompiler es2panda…）和 graphic_2d
的 .o 全部建好。

### 步骤 4：只删 graphic_2d 的 .o（强制 CodeQL 重追踪）
```bash
G2OBJ="$OUT/obj/foundation/graphic/graphic_2d"
find "$G2OBJ" -name "*.o" | wc -l           # 期望 ~1367
find "$G2OBJ" -name "*.o" -delete
find "$G2OBJ" -name "*.o" | wc -l           # 期望 0
# .ninja / .so / 依赖 .o 保持不动，ninja 会跳过依赖、只重编 graphic_2d .o
```

### 步骤 5：CodeQL 建库（内存受限参数）
```bash
rm -rf "$DB"
nohup $CQL database create "$DB" \
  --language=cpp \
  --source-root="$G2D" \
  --working-dir="$OHOS" \
  --command=$HELPERS/codeql_build_cmd.sh \
  --ram=12288 -j 2 --overwrite \
  > /tmp/codeql_build.log 2>&1 &
```
- `--command` 用 wrapper（ninja `-j8 -k0 graphic_2d`，exit 0），**绝不走 build.sh**。
- `--ram=12288` 限制 import java 堆到 12 GiB（fits in ~15–23 GiB free）。
- `-j 2` 限制 import 线程。

CodeQL 这次只会重编 ~1367 个 graphic_2d .o（依赖已 up-to-date 被跳过），
约 25–40 min；随后 TRAP import 约 25–30 min。

### 步骤 6：若 import 仍卡死/OOM（救援路径）
若 §5 的 import 阶段内存顶死 48.8 GiB 不前进：
```bash
bash $HELPERS/kill_build.sh                  # 杀掉卡死的 codeql
DB=$OHOS/codeql/graphic_2d_db
rm -rf "$DB/db-cpp"                          # 删损坏的数据集，保留 trap/
$CQL database finalize --ram=12288 -j 1 "$DB"   # 只重跑 import，不重新 extract
```
finalize 会从已抽好的 `trap/` 重新 import，无需重编译。本记录首次重建即用
此救援路径成功（import 耗时 27m38s）。

### 步骤 7：验证
```bash
$CQL database print-baseline "$DB"
# 期望：Counted a baseline of 1261997 lines of code for cpp.
ls "$DB"            # 应有 baseline-info.json codeql-database.yml db-cpp diagnostic log src.zip
du -sh "$DB"        # 约 4.6 GiB
```

---

## 3. 辅助脚本（`$OHOS/codeql/rebuild_helpers/`）

| 脚本 | 作用 |
|---|---|
| `dedup_ninja.pl <out>` | `gn gen` 后跑；删除所有重复输出 build 边（自引用 stamp + 重复 .o）。**唯一必须的修复脚本** |
| `codeql_build_cmd.sh` | CodeQL `--command` 的 wrapper：ninja `-j8 -k0 graphic_2d`，exit 0 |
| `kill_build.sh` | 杀掉卡死的 codeql/ninja/extractor（pattern 写在文件里避免误杀自己的 shell） |

> 这些脚本里的路径是**硬编码本环境绝对路径**。换机器/换分支需改
> `OHOS=` 与 `--source-root`。

---

## 4. 故障排查

| 现象 | 原因 | 处理 |
|---|---|---|
| `ninja: error: ...: multiple rules generate ...` | gn gen 后未 dedup | 跑 `dedup_ninja.pl` |
| `ninja: error: loading '.../bootanimation.ninja': No such file` | 删过 graphic_2d obj 目录（连 .ninja 一起删了） | `$GN gen out/rk3568` 重生成后回 §2 |
| CodeQL 构建飞快但 DB 很小/空 | .o 没删，ninja 全跳过 | §2.4 删 .o 后重跑 §2.5 |
| build 阶段 OOM-kill 某个 TU | -j 过高 | DB 仍可用（缺 1–2 个 TU）；要完整就改 wrapper 为 `-j6` 重跑 §2.5 |
| import 阶段内存 100% 不前进 | 默认 `--ram`/`-j` 过高 | §2.6 救援路径：`finalize --ram=12288 -j1` |
| `CodeQL is out of memory` (内部 OOM) | `--ram` 太小（如 4096） | 提到 `--ram=12288` |
| `build.sh` 一跑又出现 multiple rules | build.sh 重跑 gn gen 带回冲突 | CodeQL 用 wrapper 直跑 ninja；dedup 仅对静态 ninja 文件有效 |

---

## 5. 速查（一屏命令）

```bash
OHOS=/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/code
G2D=$OHOS/foundation/graphic/graphic_2d; OUT=$OHOS/out/rk3568
DB=$OHOS/codeql/graphic_2d_db
CQL=/opt/codeql/2.26.1/codeql/codeql
NINJA=$OHOS/prebuilts/build-tools/linux-x86/bin/ninja
H=$OHOS/codeql/rebuild_helpers

# 0) 内存基线
cat /sys/fs/cgroup/memory/memory.limit_in_bytes

# 1) (如需) gn gen
cd $OHOS && $OHOS/prebuilts/build-tools/linux-x86/bin/gn gen out/rk3568

# 2) 去重复规则
perl $H/dedup_ninja.pl "$OUT"
$NINJA -C "$OUT" -n -j1 graphic_2d >/dev/null 2>&1 && echo OK

# 3) 快速全量(无CodeQL)
nohup $NINJA -C "$OUT" -j16 -k0 graphic_2d > /tmp/plain_build.log 2>&1 &

# 4) 删 graphic_2d .o
find "$OUT/obj/foundation/graphic/graphic_2d" -name '*.o' -delete

# 5) CodeQL 建库
rm -rf "$DB"
nohup $CQL database create "$DB" --language=cpp --source-root="$G2D" \
  --working-dir="$OHOS" --command=$H/codeql_build_cmd.sh \
  --ram=12288 -j 2 --overwrite > /tmp/codeql_build.log 2>&1 &

# 6) (import 卡死时) 救援
bash $H/kill_build.sh; rm -rf "$DB/db-cpp"
$CQL database finalize --ram=12288 -j 1 "$DB"

# 7) 验证
$CQL database print-baseline "$DB"
```

---

## 6. 运行记录（首次构建，2026-07-31）

**环境**：rk3568 product，`out/rk3568` 已有 Jul-24 全量产物；graphic_2d 原有
1367 个 .o。CodeQL 2.26.1。

**时间线（均为本机实际耗时）**
1. 调研：确认 7 个子仓均属 OpenHarmony 单仓、GN 构建、不能独立编译；CodeQL
   追踪一次覆盖目标 part 的构建即可。
2. 选 `-T graphic_2d`（part 名）作构建目标；dry-run 发现 `out/rk3568` 已全量
   建好，ninja「无活可干」→ CodeQL 会得空 DB。
3. 删 `obj/foundation/graphic/graphic_2d/`（1367 .o，1.8 GiB）强制重编。
4. 命中**约束 1.2**：`ninja -t targets` 报 `toolchain.ninja:463: multiple
   rules generate ...Contacts_DataAbility.stamp`。逐个排查发现 273 处自引用
   stamp + 多处跨子仓重复 .o。
5. 编 `dedup_ninja.pl` 单遍清除全部重复输出边。
6. `$GN gen` 重生成（恢复被删的 graphic_2d .ninja 子文件），重跑 dedup。
7. 首次 `codeql database create -j8`（无 `--ram`）：构建期 1 个 extractor 被
   cgroup OOM-kill（重 TU）；import 阶段内存顶死 100% 不前进。**中断。**
8. 发现**约束 1.1**：cgroup 48.8 GiB 上限。改用两阶段：
   - 平跑 `ninja -j16 -k0 graphic_2d`（无 CodeQL，~24 min）建好依赖+graphic_2d .o。
   - 只删 graphic_2d .o。
   - `codeql database create --command=wrapper --ram=12288 -j2`：CodeQL 只重编
     graphic_2d 的 1367 .o（依赖跳过），构建~45 min，~1.26M LoC 入库。
9. import 再次卡死（中间用了 `--ram=4096` → 内部 OOM）。走救援路径：
   `kill_build.sh` → `rm -rf db-cpp` → `database finalize --ram=12288 -j1`，
   复用已抽好的 `trap/`，import 27m38s 完成。
10. 验证：`print-baseline` = 1,261,997 行 cpp；DB 4.6 GiB。

**产物**：`$DB`（queryable）。完整度 ≈99.9%（build 期 1 个 TU 被 OOM-kill）。

**留下的环境改动**
- `out/rk3568/toolchain.ninja` 及若干测试子仓 `.ninja` 被 `dedup_ninja.pl`
  修改过（去重复规则）。原 `toolchain.ninja` 备份在
  `out/rk3568/toolchain.ninja.bak.codeql`。
- `out/rk3568` 现为「全量已建好」状态（含 CodeQL 重编的 graphic_2d .o）。
- `$OHOS/codeql/graphic_2d_db` 数据库；`$OHOS/codeql/rebuild_helpers/` 脚本。
