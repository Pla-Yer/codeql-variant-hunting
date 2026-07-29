# CodeQL 穿刺实验实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在 rosen none(1M LoC) 库上找到一条让 CodeQL 数据流方法（localTaint/IRGuards/全局流）端到端跑通种子→发现的"正确用法配方"，并用 graphic2d build(110M) 库做阴性对照坐实根因=库规模。

**Architecture:** 三段式——P1 受控单轴扫描（rosen none 为主，正例先行）→ P2 端到端黄金路径 → P3 阴性对照。每个实验 = 写 query → compile-check → 经进程回收的 run → 记录（compile s/eval s/结果数或 unknown/完成?）→ commit。共享谓词放 `Biopsy*Model.qll`，每实验 query 仅 from/where/select。

**Tech Stack:** CodeQL 2.26.1 + cpp-all 12.0.0（`/opt/codeql/2.26.1`）；rosen none 库 + graphic2d build 库；Python 3（运行包装器，复用 `scripts/probe_capabilities.py` 的进程回收模式）。

**Spec:** `docs/codeql-biopsy-experiment-design.md`

## Global Constraints

- **不得猜测 CodeQL 指令/API。** 每个 QL 片段与 CLI flag 必须有来源：① 库源码 `/opt/codeql/2.26.1/codeql/qlpacks/codeql/cpp-all/12.0.0/...`；② 官方文档 `https://codeql.github.com/docs/codeql-language-guides/codeql-for-cpp/`（数据流页 / 守卫库页）；③ `codeql <cmd> --help`；④ 本仓 `scripts/probe_capabilities.py` / `patterns/ipc-ownership-guard/*.qll`。指令下方用 `[src: ...]` 标注来源。新 flag 必先 `--help` 实证再用。
- **skill 路径：** 实验在 dev skill `/srv/workspace/G2D-Sec/codeql-variant-hunting`；config 旧版改进完成才同步。
- **M2 源码先行：** effectiveGuard 已拆为「守卫枚举 + `gc.controls()`(IRGuards) + localTaint」三段（`guard_model.qll:70-94`）；`controls()` 隐式拉 IR+DataFlow+SSA（`IRGuards.qll:7,295,296,376`）。
- **M3 正例先行：** 守卫/污点方法先在**有守卫正例** `HasTypeface@2133`(guard@2132, source ReadUint64@2126, client_to_service) 上跑 `exists`；能完成才测无守卫种子 `ClearUifirstCache@1310`(source@1305, client_to_render) 的 `not exists`。
- **M5 "未知"非"0"：** 超时/失败记 `result_count=unknown`，不得记 0。
- **M6 进程回收：** 每跑经 `run_biopsy_query.py`（`start_new_session=True`+`os.killpg(SIGKILL)`+`_kill_java_orphans`+清 `db-cpp/default/cache/.lock`），照搬 `probe_capabilities.py:50-110`。
- **库：** rosen none = `/srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db`（991,442 LoC, buildMode=none）；graphic2d build = `/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db`（110,812,001 LoC）。
- **运行须在 qlpack 内：** 裸 `.ql` 无法解析 `import cpp`（已实证）；须在声明 `codeql/cpp-all: "*"` 依赖的 qlpack 内跑 `[src: 实测 smoke_local_taint.ql 跑通]`。
- **每任务一 commit：** 提交查询 + 结果片段。

---

## File Structure

```
/srv/workspace/G2D-Sec/hunts/codeql-biopsy/
  qlpack.yml                       # name: g2d-sec/biopsy; deps: codeql/cpp-all
  codeql-pack.lock.yml             # codeql pack install 生成
  BiopsyASTModel.qll               # AST-only 源/汇/守卫名谓词（不 import DataFlow）
  BiopsyFlowModel.qll              # +DataFlow/TaintTracking: isReadUint64Output(asDefiningArgument)
  BiopsyGuardModel.qll             # +IRGuards: effectiveGuard（照搬 guard_model.qll）
  queries/*.ql                     # 每实验一个 query
  results/biopsy/matrix.csv        # 决策矩阵（append-only）
  results/biopsy/recipe.md         # 最终配方
/srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py  # 进程回收运行器
```

模型分层是有意为之：E0/E6-0 只用 AST 模型（不拉 DataFlow），E1-E5/E7 用 Flow 模型，E6 用 Guard 模型——隔离 import 成本本身是 A3 验证的一部分。

---

## Task 0: 脚手架（qlpack + 模型 + 运行器 + matrix 表头）

**Files:**
- Create: `/srv/workspace/G2D-Sec/hunts/codeql-biopsy/qlpack.yml`
- Create: `/srv/workspace/G2D-Sec/hunts/codeql-biopsy/BiopsyASTModel.qll`
- Create: `/srv/workspace/G2D-Sec/hunts/codeql-biopsy/BiopsyFlowModel.qll`
- Create: `/srv/workspace/G2D-Sec/hunts/codeql-biopsy/BiopsyGuardModel.qll`
- Create: `/srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py`
- Create: `/srv/workspace/G2D-Sec/hunts/codeql-biopsy/results/biopsy/matrix.csv`

**Interfaces:**
- Produces: `BiopsyASTModel.qll` 谓词 `isReadUint64Call/isCacheOpCall/isExtractPidCall/isIsValidCallingPidCall/isOwnershipGuard`；`BiopsyFlowModel.qll` 谓词 `isReadUint64Output(DataFlow::Node)`；`BiopsyGuardModel.qll` 谓词 `effectiveGuard(FunctionCall,FunctionCall,GuardCondition)`、`getGuardCheckedValue(GuardCondition)->Expr`、`isOwnershipGuardCondition(GuardCondition)`。后续任务 import 这些。
- Produces: `run_biopsy_query.py --db --query --label [--ram MB] [--threads N] [--timeout S]`，输出 `results/biopsy/<label>.{bqrs,csv,log}` + 向 `matrix.csv` append 一行 `label,db,ram,threads,compile_s,eval_s,result_count,completion`。

- [ ] **Step 1: 实证 CLI flags（不猜测）**

Run:
```bash
codeql query run --help 2>&1 | grep -iE '\-\-(ram|threads|database|output)'
codeql query compile --help 2>&1 | grep -iE '\-\-(check-only|additional-packs)'
codeql pack install --help 2>&1 | head -20
```
Expected: 确认 `-M, --ram=<MB>`、`-j, --threads=<num>`、`-d, --database`、`-o, --output`、`--check-only`、`--additional-packs` 均存在。`[src: codeql --help]`

- [ ] **Step 2: 写 qlpack.yml**

```yaml
name: g2d-sec/biopsy
version: 0.1.0
extractor: cpp
dependencies:
  codeql/cpp-all: "*"
```
`[src: references/codeql-compat/2.26.1-cpp-all-12.0.0/qlpack.yml 同款结构]`

- [ ] **Step 3: 生成 lock + 安装依赖**

Run:
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy && codeql pack install .
```
Expected: 生成 `codeql-pack.lock.yml`，`dependencies` 非空（含 `codeql/cpp-all` 版本）。`[src: codeql pack install --help]`

- [ ] **Step 4: 写 BiopsyASTModel.qll（AST-only，不 import DataFlow）**

```ql
/** AST-only model for biopsy. Deliberately does NOT import DataFlow/IRGuards
 *  so E0/E6-0 incur no dataflow/IR relation cost (A3 isolation). */
import cpp

predicate isReadUint64Call(FunctionCall fc) { fc.getTarget().getName() = "ReadUint64" }

predicate isCacheOpCall(FunctionCall fc) {
  fc.getTarget().getName() in [
    "ClearUifirstCache", "ReleaseDrawingImageCache", "GetDrawingImageCache",
    "ReleasePixelMapCache", "RegisterTypeface", "UnRegisterTypeface", "HasTypeface",
    "AvcodecVideoGet"
  ]
}

predicate isExtractPidCall(FunctionCall fc) { fc.getTarget().getName() = "ExtractPid" }
predicate isIsValidCallingPidCall(FunctionCall fc) { fc.getTarget().getName() = "IsValidCallingPid" }
predicate isOwnershipGuard(FunctionCall fc) { isExtractPidCall(fc) or isIsValidCallingPidCall(fc) }
```
`[src: patterns/ipc-ownership-guard/VariantModel.qll:44-77 同源，收窄到实验用 sink 集]`

- [ ] **Step 5: 写 BiopsyFlowModel.qll（+DataFlow/TaintTracking）**

```ql
/** Flow model: adds DataFlow + TaintTracking. isReadUint64Output uses
 *  asDefiningArgument() — the value WRITTEN by ReadUint64(uint64_t&) to its
 *  reference param, not the input value. */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import BiopsyASTModel

/** A DataFlow::Node representing the value written by ReadUint64 to its
 *  reference parameter (post-call output value). */
predicate isReadUint64Output(DataFlow::Node n) {
  exists(FunctionCall fc |
    isReadUint64Call(fc) and
    n.asDefiningArgument() = fc.getArgument(0)
  )
}
```
`[src: asDefiningArgument 来自 /opt/codeql/.../cpp-all/12.0.0/semmle/code/cpp/ir/dataflow/internal/DataFlowUtil.qll（"use asDefiningArgument instead of asExpr"）+ guard_model.qll:87-92 + 官方数据流页 asExpr/asParameter/asIndirectExpr 节点映射]`

- [ ] **Step 6: 写 BiopsyGuardModel.qll（+IRGuards，照搬 guard_model.qll）**

```ql
/** Guard model: effectiveGuard = guard-enumeration + gc.controls() (IRGuards)
 *  + localTaint(source -> guardCheckedValue). Copied verbatim from
 *  patterns/ipc-ownership-guard/guard_model.qll:32-94 for ablation. */
import cpp
import semmle.code.cpp.controlflow.IRGuards
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import BiopsyASTModel

predicate isOwnershipGuardCondition(GuardCondition gc) {
  exists(FunctionCall fc | isOwnershipGuard(fc) and fc = gc.(FunctionCall))
  or
  exists(FunctionCall fc | isOwnershipGuard(fc) and gc = fc.getParent+())
}

Expr getGuardCheckedValue(GuardCondition gc) {
  exists(FunctionCall fc |
    isExtractPidCall(fc) and
    (fc = gc.(FunctionCall) or gc = fc.getParent+()) and
    result = fc.getArgument(0)
  )
  or
  exists(FunctionCall fc, FunctionCall inner |
    isIsValidCallingPidCall(fc) and
    (fc = gc.(FunctionCall) or gc = fc.getParent+()) and
    inner = fc.getArgument(0).(FunctionCall) and
    isExtractPidCall(inner) and
    result = inner.getArgument(0)
  )
}

predicate effectiveGuard(FunctionCall sourceCall, FunctionCall sinkCall, GuardCondition gc) {
  isOwnershipGuardCondition(gc) and
  gc.(Expr).getEnclosingFunction() = sinkCall.getEnclosingFunction() and
  exists(BasicBlock controlledBlock, boolean testIsTrue |
    gc.controls(controlledBlock, testIsTrue) and
    sinkCall.getEnclosingStmt().getBasicBlock() = controlledBlock
  ) and
  exists(DataFlow::Node sourceOutput |
    sourceOutput.asDefiningArgument() = sourceCall.getArgument(0) and
    TaintTracking::localTaint(sourceOutput, DataFlow::exprNode(getGuardCheckedValue(gc)))
  )
}
```
`[src: 逐行照搬 patterns/ipc-ownership-guard/guard_model.qll:32-94；controls(b,testIsTrue) 语义见官方守卫库页"holds if block is only entered if the value of this condition is testIsTrue"]`

- [ ] **Step 7: 写 run_biopsy_query.py（照搬 probe_capabilities.py 进程回收）**

```python
#!/usr/bin/env python3
"""Run one biopsy query with process-group reaping + matrix append.
Pattern copied from scripts/probe_capabilities.py:50-110 (start_new_session +
killpg + _kill_java_orphans + clear_cache_lock). Adds --ram/-M (verified via
`codeql query run --help`) and a matrix.csv row."""
from __future__ import annotations
import argparse, csv, os, signal, subprocess, time
from pathlib import Path

CODEQL_CACHE_LOCK = "db-cpp/default/cache/.lock"

def _kill_java_orphans() -> None:
    for entry in Path("/proc").iterdir():
        if not entry.name.isdigit():
            continue
        try:
            comm = (entry / "comm").read_text()
        except (OSError, UnicodeDecodeError):
            continue
        if "java" in comm:
            try: os.kill(int(entry.name), signal.SIGKILL)
            except (ProcessLookupError, PermissionError): pass

def clear_cache_lock(db: str) -> None:
    try: (Path(db) / CODEQL_CACHE_LOCK).unlink(missing_ok=True)
    except OSError: pass

def run_with_reap(cmd: list[str], timeout: int) -> tuple[int, str, str]:
    proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                            text=True, start_new_session=True)
    try:
        out, err = proc.communicate(timeout=timeout)
        return proc.returncode, out, err
    except subprocess.TimeoutExpired:
        try: os.killpg(os.getpgid(proc.pid), signal.SIGKILL)
        except (ProcessLookupError, PermissionError):
            try: proc.kill()
            except ProcessLookupError: pass
        try: proc.communicate(timeout=10)
        except Exception: pass
        _kill_java_orphans()
        return -1, "", f"TIMEOUT after {timeout}s"

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--db", required=True)
    ap.add_argument("--query", required=True)
    ap.add_argument("--label", required=True)
    ap.add_argument("--ram", type=int, default=0, help="MB (0=default)")
    ap.add_argument("--threads", type=int, default=0)
    ap.add_argument("--timeout", type=int, default=600)
    ap.add_argument("--outdir", default="results/biopsy")
    args = ap.parse_args()

    outdir = Path(args.outdir); outdir.mkdir(parents=True, exist_ok=True)
    bqrs = outdir / f"{args.label}.bqrs"; csv_p = outdir / f"{args.label}.csv"; log = outdir / f"{args.label}.log"

    # 1. compile-check
    t = time.time()
    cc = subprocess.run(["codeql","query","compile","--check-only",args.query],
                        capture_output=True, text=True, timeout=120)
    compile_s = int(time.time() - t)
    log.write_text(f"=== {args.label} ===\nDB={args.db} ram={args.ram} threads={args.threads}\n"
                   f"[compile] exit={cc.returncode} {compile_s}s\n{cc.stderr}\n")
    if cc.returncode != 0:
        _append_matrix(args, compile_s, 0, "compile_failed", "unknown")
        return 1

    # 2. run on DB
    clear_cache_lock(args.db)
    cmd = ["codeql","query","run","--database",args.db,"--output",str(bqrs),
           "--threads",str(args.threads)]
    if args.ram: cmd += ["--ram",str(args.ram)]
    cmd.append(args.query)
    t = time.time()
    code, out, err = run_with_reap(cmd, args.timeout)
    eval_s = int(time.time() - t)
    log.write_text(log.read_text() + f"[eval] exit={code} {eval_s}s\n{err}\n")

    if code == -1:
        clear_cache_lock(args.db)
        _append_matrix(args, compile_s, eval_s, "timeout", "unknown")
        return 0  # timeout is a valid experiment outcome
    if code != 0:
        _append_matrix(args, compile_s, eval_s, "error", "unknown")
        return 1

    # 3. decode
    subprocess.run(["codeql","bqrs","decode",str(bqrs),"--format","csv","--output",str(csv_p)],
                   capture_output=True, text=True, timeout=60)
    try:
        with open(csv_p) as f: count = max(0, len(f.readlines()) - 1)
    except FileNotFoundError:
        count = "unknown"
    _append_matrix(args, compile_s, eval_s, "ok", count)
    return 0

def _append_matrix(args, compile_s, eval_s, status, count):
    row = [args.label, args.db, args.ram, args.threads, compile_s, eval_s, status, count]
    p = Path("results/biopsy/matrix.csv")
    if not p.exists():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text("label,db,ram,threads,compile_s,eval_s,status,result_count\n")
    with open(p, "a") as f: f.write(",".join(str(x) for x in row) + "\n")

if __name__ == "__main__":
    raise SystemExit(main())
```
`[src: 进程回收逐字照搬 scripts/probe_capabilities.py:50-110；--ram/-M/-j/-d/-o flags 见 `codeql query run --help`]`

- [ ] **Step 8: 实证脚手架能跑（smoke）**

Run:
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
cp /root/.config/opencode/skills/codeql-variant-hunting/references/codeql-compat/2.26.1-cpp-all-12.0.0/smoke_local_taint.ql queries/smoke.ql
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/smoke.ql --label T0-smoke --timeout 300
cat results/biopsy/matrix.csv
```
Expected: `matrix.csv` 出现一行 `T0-smoke,...,ok,<正数>`（已实测 smoke 在 rosen 上 ~81s 跑通）。`[src: 实测 smoke_local_taint.ql 已在 rosen 跑通 81s]`

- [ ] **Step 9: Commit**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && git add scripts/run_biopsy_query.py && git commit -m "feat: add biopsy query runner with process reaping"
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy && git init 2>/dev/null; git add -A && git commit -m "feat: biopsy workspace scaffold (qlpack + models + runner smoke)"
```

---

## Task 1: E0 抽取门（两库，门所有流实验）

**Files:**
- Create: `queries/e0-extraction-gate.ql`

**Interfaces:**
- Produces: 确认两库各含 source/sink/guard call、`getTarget()` 解析、`asDefiningArgument` 节点、source/sink 在预期函数。不通过则该库后续流实验挂起。

- [ ] **Step 1: 写 query**

```ql
/** E0 extraction gate: confirm primitives exist before any flow experiment.
 *  Pure AST + one asDefiningArgument existence check. No localTaint/controls. */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import BiopsyASTModel
import BiopsyFlowModel

from FunctionCall src, FunctionCall sink, FunctionCall guard, DataFlow::Node out
where
  isReadUint64Call(src) and
  isCacheOpCall(sink) and
  isOwnershipGuard(guard) and
  src.getEnclosingFunction().getName() = "OnRemoteRequest" and
  sink.getEnclosingFunction() = src.getEnclosingFunction() and
  guard.getEnclosingFunction() = src.getEnclosingFunction() and
  out.asDefiningArgument() = src.getArgument(0)
select
  src.getLocation().getFile().getBaseName(),
  src.getLocation().getStartLine(), src.getTarget().getName(),
  sink.getLocation().getStartLine(), sink.getTarget().getName(),
  guard.getLocation().getStartLine(), guard.getTarget().getName()
```
`[src: AST 谓词见 BiopsyASTModel.qll；asDefiningArgument 节点存在性见 BiopsyFlowModel.qll；getEnclosingFunction/getStartLine/getTarget 见官方 functions-in-cpp/expressions 页]`

- [ ] **Step 2: compile-check + run 两库**

```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e0-extraction-gate.ql --label E0-rosen --timeout 300
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db \
  --query queries/e0-extraction-gate.ql --label E0-build --timeout 600
cat results/biopsy/E0-rosen.csv | head -5
cat results/biopsy/E0-build.csv | head -5
```
Expected: 两库 `result_count > 0` 且 CSV 含种子行（rosen: `rs_client_to_render_connection_stub.cpp,1305,...,1310,ClearUifirstCache,...`）与正例行（`rs_client_to_service_connection_stub.cpp,2126,...,2133,HasTypeface,...,2132,...`）。若任库 0 → 该库流实验挂起，记 unknown 原因。`[src: 种子/正例行号见 run-record §2/§3]`

- [ ] **Step 3: Commit**
```bash
git add queries/e0-extraction-gate.ql results/biopsy/E0-*.csv results/biopsy/matrix.csv && git commit -m "exp: E0 extraction gate (rosen+build)"
```

---

## Task 2: E1 DB 轴 + E2 RAM 轴（per-pair localTaint seed，两库 × 两 RAM）

**Files:**
- Create: `queries/e1-perpair-localtaint-seed.ql`

**Interfaces:**
- Consumes: E0 通过（种子节点存在）。
- Produces: 确认 DB 规模是否决定成败（A1/A2）+ RAM 是否改善（A4）。

- [ ] **Step 1: 写 query（per-pair 钉死 1305→1310，asDefiningArgument source）**

```ql
/** E1/E2: per-pair localTaint on seed (ReadUint64@1305 -> ClearUifirstCache@1310).
 *  Pins one source + one sink line to avoid Cartesian explosion (B4). */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import BiopsyASTModel
import BiopsyFlowModel

from DataFlow::Node src, DataFlow::Node sink
where
  exists(FunctionCall r, FunctionCall s |
    isReadUint64Call(r) and isCacheOpCall(s) and
    r.getLocation().getStartLine() = 1305 and
    s.getLocation().getStartLine() = 1310 and
    src.asDefiningArgument() = r.getArgument(0) and
    sink = DataFlow::exprNode(s.getArgument(0))
  ) and
  TaintTracking::localTaint(src, sink)
select "seed-pair-connected", src.asDefiningArgument().getLocation().getStartLine()
```
`[src: localTaint(Node,Node) 见官方数据流页"local taint tracking"；asDefiningArgument 见 BiopsyFlowModel.qll；per-pair 钉死行见 budget-protocol.md 决策矩阵]`

- [ ] **Step 2: 跑 4 组（两库 × 默认/32G RAM）**

```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
RUN=scripts/run_biopsy_query.py
DB_R=/srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db
DB_B=/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db
python3 $RUN --db $DB_R --query queries/e1-perpair-localtaint-seed.ql --label E1-rosen-def --timeout 300
python3 $RUN --db $DB_R --query queries/e1-perpair-localtaint-seed.ql --label E2-rosen-32G --ram 32768 --timeout 300
python3 $RUN --db $DB_B --query queries/e1-perpair-localtaint-seed.ql --label E1-build-def --timeout 900
python3 $RUN --db $DB_B --query queries/e1-perpair-localtaint-seed.ql --label E2-build-32G --ram 32768 --timeout 900
cat results/biopsy/matrix.csv
```
Expected（须据实记录，下为假设）: `E1-rosen-def`=ok/连上；`E1-build-def`=timeout/unknown；`E2-rosen-32G` 与默认差异小；`E2-build-32G` 仍 timeout/unknown（坐实 A1 根因=库非 RAM）。`[src: --ram 32768=32GB 见 `codeql query run --help`(-M,--ram=<MB>)]`

- [ ] **Step 3: Commit**
```bash
git add queries/e1-perpair-localtaint-seed.ql results/biopsy/E1-* results/biopsy/E2-* results/biopsy/matrix.csv && git commit -m "exp: E1 DB axis + E2 RAM axis (per-pair seed localTaint)"
```

---

## Task 3: E3 scope 轴（rosen：全函数 localTaint vs per-pair）

**Files:**
- Create: `queries/e3-fullfunc-localtaint-seed.ql`

**Interfaces:**
- Produces: 量化 per-pair vs 全函数差距（A2/B4），坐实"per-pair 应作默认"。

- [ ] **Step 1: 写 query（全函数 localTaint，种子 source→任意 sink）**

```ql
/** E3: full-function localTaint (seed source -> any cache op in same function).
 *  Contrast with E1 per-pair. Expected far slower (B4). */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import BiopsyASTModel
import BiopsyFlowModel

from DataFlow::Node src, DataFlow::Node sink, FunctionCall s
where
  exists(FunctionCall r |
    isReadUint64Call(r) and r.getLocation().getStartLine() = 1305 and
    src.asDefiningArgument() = r.getArgument(0)
  ) and
  isCacheOpCall(s) and
  s.getEnclosingFunction().getName() = "OnRemoteRequest" and
  sink = DataFlow::exprNode(s.getArgument(0)) and
  TaintTracking::localTaint(src, sink)
select s.getLocation().getStartLine(), s.getTarget().getName()
```
`[src: 同 E1，放开 sink 行约束以对比 per-pair]`

- [ ] **Step 2: 跑全函数 vs 已有 per-pair(E1-rosen-def)**

```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e3-fullfunc-localtaint-seed.ql --label E3-rosen-fullfunc --timeout 600
cat results/biopsy/matrix.csv | grep -E "E1-rosen-def|E3-rosen-fullfunc"
```
Expected: E3 eval_s >> E1 eval_s（已实测无约束 smoke 81s/46M 行；per-pair 应秒级）。若 E3 超时记 unknown。`[src: 无约束 smoke 实测 81s/46M 行]`

- [ ] **Step 3: Commit**
```bash
git add queries/e3-fullfunc-localtaint-seed.ql results/biopsy/E3-* results/biopsy/matrix.csv && git commit -m "exp: E3 scope axis (full-func vs per-pair)"
```

---

## Task 4: E4 source 建模轴（asExpr vs asDefiningArgument）

**Files:**
- Create: `queries/e4-perpair-asexpr.ql`

**Interfaces:**
- Produces: 证 `asDefiningArgument` 是正解；`asExpr` 追输入值语义错误不可用。

- [ ] **Step 1: 写 query（per-pair，source 用 asExpr）**

```ql
/** E4: per-pair seed, but source = asExpr() (input value, WRONG for ReadUint64(uint64_t&)).
 *  Contrast with E1 (asDefiningArgument). */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import BiopsyASTModel

from DataFlow::Node src, DataFlow::Node sink
where
  exists(FunctionCall r, FunctionCall s |
    isReadUint64Call(r) and isCacheOpCall(s) and
    r.getLocation().getStartLine() = 1305 and
    s.getLocation().getStartLine() = 1310 and
    src.asExpr() = r.getArgument(0) and
    sink = DataFlow::exprNode(s.getArgument(0))
  ) and
  TaintTracking::localTaint(src, sink)
select "asexpr-pair-connected"
```
`[src: asExpr() 见官方数据流页 Node.asExpr；语义对比见 DataFlowUtil.qll("use asDefiningArgument instead of asExpr")]`

- [ ] **Step 2: 跑 + 对比 E1-rosen-def**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e4-perpair-asexpr.ql --label E4-rosen-asexpr --timeout 300
cat results/biopsy/matrix.csv | grep -E "E1-rosen-def|E4-rosen-asexpr"
```
Expected: E4 用 asExpr 追调用前输入值（非攻击者输出值），语义错误；可能连上但追踪错误值，或为空；总之判 asDefiningArgument(E1) 为正解。`[src: probe-failure-analysis §3 + 用户确认]`

- [ ] **Step 3: Commit**
```bash
git add queries/e4-perpair-asexpr.ql results/biopsy/E4-* results/biopsy/matrix.csv && git commit -m "exp: E4 source modeling axis (asExpr vs asDefiningArgument)"
```

---

## Task 5: E5a–d 方法/语义阶梯

**Files:**
- Create: `queries/e5a-localflow-direct.ql`, `queries/e5a-localtaint-direct.ql`, `queries/e5b-localtaint-arith.ql`, `queries/e5c-killed.ql`, `queries/e5d-shapes.ql`

**Interfaces:**
- Produces: 区分 localFlow vs localTaint 在直传/算术/kill 后/cast-field 的命中情况。失败先回 E0 而非定义预期。

- [ ] **Step 1: 写 E5a 两个直传 query（localFlow + localTaint，种子 1305→1310）**

`queries/e5a-localflow-direct.ql`:
```ql
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import BiopsyASTModel
import BiopsyFlowModel
from DataFlow::Node src, DataFlow::Node sink
where
  exists(FunctionCall r, FunctionCall s |
    isReadUint64Call(r) and isCacheOpCall(s) and
    r.getLocation().getStartLine() = 1305 and s.getLocation().getStartLine() = 1310 and
    src.asDefiningArgument() = r.getArgument(0) and
    sink = DataFlow::exprNode(s.getArgument(0))) and
  DataFlow::localFlow(src, sink)
select "e5a-localflow-direct"
```
`queries/e5a-localtaint-direct.ql`: 同上但 `TaintTracking::localTaint(src, sink)` + `import semmle.code.cpp.dataflow.new.TaintTracking`。
`[src: localFlow vs localTaint 见官方数据流页"local data flow"/"local taint tracking"；预期：直传两者都应命中]`

- [ ] **Step 2: 写 E5b（算术）/E5c（kill 后）/E5d（cast-field）**

E5b: 用 `ReadUint64(id); Sink(id + 1)` 形状（在测试 cpp 里造；若 rosen 内无此形状则跳到 E5d）。E5c: `ReadUint64(id); id=trusted; Sink(id)`（值被覆盖，两者都不应从旧定义命中）。E5d: cast/字段/中间变量形状实测。
> 若 rosen 内无 E5b/c 形状，用 `tests/` 下自造最小 cpp（见 Task 13 测试包模式）。先 `codeql database create` mini-DB 或复用 q2-flow 测试 cpp。
`[src: 形状定义见 budget-protocol.md "Q2 flow method selection"]`

- [ ] **Step 3: 跑 E5a 两库**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e5a-localflow-direct.ql --label E5a-localflow --timeout 300
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e5a-localtaint-direct.ql --label E5a-localtaint --timeout 300
```
Expected: 直传两者都应命中。若 localFlow 失败 → 先回 E0 查 source/sink 建模/抽取，不定义成预期。`[src: 用户 E5 修正]`

- [ ] **Step 4: Commit**
```bash
git add queries/e5*.ql results/biopsy/E5a-* results/biopsy/matrix.csv && git commit -m "exp: E5 method/semantic ladder (localFlow/localTaint/arith/killed/shapes)"
```

---

## Task 6: E6-0 guard 枚举计数

**Files:**
- Create: `queries/e6-0-guard-count.ql`

**Interfaces:**
- Produces: 量 ownership guard 候选数（搜索空间基线）。

- [ ] **Step 1: 写 query（AST-only，计数 guard）**
```ql
import cpp
import BiopsyASTModel
from int n
where n = count(FunctionCall fc | isOwnershipGuard(fc) and fc.getEnclosingFunction().getName() = "OnRemoteRequest")
select "ownership-guard-count", n
```
`[src: count 聚合见 probe_resolved_call_rate.ql；AST 谓词见 BiopsyASTModel.qll]`

- [ ] **Step 2: 跑两库**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e6-0-guard-count.ql --label E6-0-rosen --timeout 120
```
Expected: ok, 正数（client_to_render 18 守卫点见 run-record §2 R0）。`[src: run-record §2]`

- [ ] **Step 3: Commit**
```bash
git add queries/e6-0-guard-count.ql results/biopsy/E6-0-* results/biopsy/matrix.csv && git commit -m "exp: E6-0 guard enumeration count"
```

---

## Task 7: E6-1..3 守卫组件消融（controls / localTaint / 组合）

**Files:**
- Create: `queries/e6-1-controls-sink.ql`, `queries/e6-2-localtaint-guardvalue.ql`, `queries/e6-3-combined.ql`

**Interfaces:**
- Consumes: E6-0 完成。
- Produces: 区分 IRGuards 单点 / localTaint 单点 / join 各自成本。

- [ ] **Step 1: 写 E6-1（精确 guard@2132 controls 精确 sink@2133 + testIsTrue）**

```ql
/** E6-1: precise guard@2132 controls precise sink@2133. MUST report testIsTrue
 *  (the boolean decides which branch controls the sink — controls() existing ≠
 *  safe branch correct). */
import cpp
import semmle.code.cpp.controlflow.IRGuards
import BiopsyASTModel
import BiopsyGuardModel

from GuardCondition gc, BasicBlock bb, boolean testIsTrue
where
  isOwnershipGuardCondition(gc) and
  gc.(Expr).getLocation().getStartLine() = 2132 and
  exists(FunctionCall sink |
    isCacheOpCall(sink) and sink.getLocation().getStartLine() = 2133 and
    sink.getEnclosingStmt().getBasicBlock() = bb) and
  gc.controls(bb, testIsTrue)
select gc.(Expr).getLocation().getStartLine(), sink_line(gc, bb), testIsTrue
```
> 注：`sink_line` 是辅助 expr；若 QL 不便内联，改 `select gc, bb, testIsTrue`。`[src: controls(b,testIsTrue) 见官方守卫库页 + IRGuards.qll:521；testIsTrue 必验见用户 E6 修正]`

- [ ] **Step 2: 写 E6-2（精确 source@2126 localTaint 精确 guardCheckedValue@2132）**

```ql
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import BiopsyASTModel
import BiopsyGuardModel
from DataFlow::Node src, Expr gval, GuardCondition gc
where
  exists(FunctionCall r |
    isReadUint64Call(r) and r.getLocation().getStartLine() = 2126 and
    src.asDefiningArgument() = r.getArgument(0)) and
  isOwnershipGuardCondition(gc) and gc.(Expr).getLocation().getStartLine() = 2132 and
  gval = getGuardCheckedValue(gc) and
  TaintTracking::localTaint(src, DataFlow::exprNode(gval))
select "e6-2-localtaint-guardvalue"
```
`[src: localTaint 见官方数据流页；getGuardCheckedValue 见 BiopsyGuardModel.qll]`

- [ ] **Step 3: 写 E6-3（精确 guard：controls + localTaint 组合 = effectiveGuard 在该对）**

```ql
import cpp
import BiopsyASTModel
import BiopsyGuardModel
from FunctionCall src, FunctionCall sink, GuardCondition gc
where
  isReadUint64Call(src) and src.getLocation().getStartLine() = 2126 and
  isCacheOpCall(sink) and sink.getLocation().getStartLine() = 2133 and
  gc.(Expr).getLocation().getStartLine() = 2132 and
  effectiveGuard(src, sink, gc)
select "e6-3-combined-positive"
```
`[src: effectiveGuard 见 BiopsyGuardModel.qll（照搬 guard_model.qll）]`

- [ ] **Step 4: 跑 3 条（rosen + 32G）**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
RUN=/srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py
DB=/srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db
python3 $RUN --db $DB --query queries/e6-1-controls-sink.ql --label E6-1-controls --ram 32768 --timeout 600
python3 $RUN --db $DB --query queries/e6-2-localtaint-guardvalue.ql --label E6-2-taint --ram 32768 --timeout 600
python3 $RUN --db $DB --query queries/e6-3-combined.ql --label E6-3-combined --ram 32768 --timeout 600
cat results/biopsy/matrix.csv | grep E6-
```
Expected: 分别得 IRGuards 单点 / localTaint 单点 / join 成本。若 E6-3 ok 且返回 1 行 → 正例 effectiveGuard 在该对成立。

- [ ] **Step 5: Commit**
```bash
git add queries/e6-1* queries/e6-2* queries/e6-3* results/biopsy/E6-1-* E6-2-* E6-3-* results/biopsy/matrix.csv && git commit -m "exp: E6-1..3 guard component ablation"
```

---

## Task 8: E6-4 放开 guard 行号，`exists effectiveGuard`

**Files:**
- Create: `queries/e6-4-exists-effectiveguard.ql`

**Interfaces:**
- Consumes: E6-1..3 完成（否则挂起）。
- Produces: 量 guard 搜索空间影响。

- [ ] **Step 1: 写 query（精确 src/sink，放开 guard）**
```ql
import cpp
import BiopsyASTModel
import BiopsyGuardModel
from FunctionCall src, FunctionCall sink
where
  isReadUint64Call(src) and src.getLocation().getStartLine() = 2126 and
  isCacheOpCall(sink) and sink.getLocation().getStartLine() = 2133 and
  exists(GuardCondition gc | effectiveGuard(src, sink, gc))
select "e6-4-exists-effectiveguard"
```
`[src: exists 见官方 QL 语言参考；effectiveGuard 见 BiopsyGuardModel.qll]`

- [ ] **Step 2: 跑**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e6-4-exists-effectiveguard.ql --label E6-4-exists --ram 32768 --timeout 600
```
Expected: ok 且 1 行（正例有守卫）。对比 E6-3 的 eval_s 量搜索空间代价。

- [ ] **Step 3: Commit**
```bash
git add queries/e6-4-* results/biopsy/E6-4-* results/biopsy/matrix.csv && git commit -m "exp: E6-4 release guard line, exists effectiveGuard"
```

---

## Task 9: E6-5 三语义回归（正例/错变量/错分支）

**Files:**
- Create: `queries/e6-5a-positive.ql`（=E6-4，作基准）, `queries/e6-5b-wrongvar.ql`, `queries/e6-5c-wrongbranch.ql`

**Interfaces:**
- Produces: 证 effectiveGuard 不假阳——错变量/错分支必须返回 0 行。

- [ ] **Step 1: 写 E6-5b（错变量：guard 查 var A，sink 用 var B）**
```ql
import cpp
import BiopsyASTModel
import BiopsyGuardModel
// pick a sink whose variable differs from the guard's checked value
from FunctionCall src, FunctionCall sink, GuardCondition gc
where
  isReadUint64Call(src) and isCacheOpCall(sink) and
  src.getEnclosingFunction() = sink.getEnclosingFunction() and
  exists(gc | effectiveGuard(src, sink, gc)) and
  // negative: guard checks a DIFFERENT var than reaches sink
  not getGuardCheckedValue(gc).(VariableAccess).getTarget() =
       sink.getArgument(0).(VariableAccess).getTarget()
select "e6-5b-wrongvar-should-be-empty"
```
`[src: VariableAccess.getTarget 见官方 expressions-in-cpp 页]`

- [ ] **Step 2: 写 E6-5c（错分支：testIsTrue 反向）**
```ql
import cpp
import semmle.code.cpp.controlflow.IRGuards
import BiopsyASTModel
import BiopsyGuardModel
from FunctionCall src, FunctionCall sink, GuardCondition gc, boolean t
where
  isReadUint64Call(src) and src.getLocation().getStartLine() = 2126 and
  isCacheOpCall(sink) and sink.getLocation().getStartLine() = 2133 and
  gc.(Expr).getLocation().getStartLine() = 2132 and
  gc.controls(sink.getEnclosingStmt().getBasicBlock(), t) and
  // WRONG branch: assert the non-safe branch
  t = false
select "e6-5c-wrongbranch-should-be-empty"
```
`[src: testIsTrue 语义见官方守卫库页 + IRGuards.qll:521]`

- [ ] **Step 3: 跑三组**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
RUN=/srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py
DB=/srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db
python3 $RUN --db $DB --query queries/e6-4-exists-effectiveguard.ql --label E6-5a-positive --ram 32768 --timeout 600
python3 $RUN --db $DB --query queries/e6-5b-wrongvar.ql --label E6-5b-wrongvar --ram 32768 --timeout 600
python3 $RUN --db $DB --query queries/e6-5c-wrongbranch.ql --label E6-5c-wrongbranch --ram 32768 --timeout 600
```
Expected: 5a=1 行；5b/5c=0 行（语义正确，不假阳）。

- [ ] **Step 4: Commit**
```bash
git add queries/e6-5* results/biopsy/E6-5-* results/biopsy/matrix.csv && git commit -m "exp: E6-5 semantic regressions (positive/wrongvar/wrongbranch)"
```

---

## Task 10: E6-6 无守卫种子 `not exists effectiveGuard`（门控）

**Files:**
- Create: `queries/e6-6-seed-not-exists.ql`

**Interfaces:**
- Consumes: **E6-1..5 全完成**（否则挂起——这是性能上限实验，非公平能力探针）。
- Produces: 负向证明成本上限。生产 Q3 不用此法（用集合差，见 Task 16）。

- [ ] **Step 1: 写 query（种子 1305→1310，not exists effectiveGuard）**
```ql
import cpp
import BiopsyASTModel
import BiopsyGuardModel
from FunctionCall src, FunctionCall sink
where
  isReadUint64Call(src) and src.getLocation().getStartLine() = 1305 and
  isCacheOpCall(sink) and sink.getLocation().getStartLine() = 1310 and
  not exists(GuardCondition gc | effectiveGuard(src, sink, gc))
select "e6-6-seed-unguarded"
```
`[src: not exists 见官方 QL 语言参考；负向求值代价见用户 E6 修正]`

- [ ] **Step 2: 跑（rosen+32G，宽松超时）**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e6-6-seed-not-exists.ql --label E6-6-seed-notexists --ram 32768 --timeout 900
```
Expected: 若完成且 1 行 → 种子无守卫确认（负向证明可行）。若 timeout/unknown → 负向证明在该规模不可行（生产改用集合差，Task 16）。两种都是合法发现。

- [ ] **Step 3: Commit**
```bash
git add queries/e6-6-* results/biopsy/E6-6-* results/biopsy/matrix.csv && git commit -m "exp: E6-6 unguarded seed not-exists (negative proof ceiling)"
```

---

## Task 11: E7a 全局流 `Global::flow`（精确 source/sink）

**Files:**
- Create: `queries/e7a-global-flow.ql`

**Interfaces:**
- Produces: 全局流能否发现种子路径或 RSImageCache 间接流（深模式价值）。

- [ ] **Step 1: 写 query（ConfigSig + Global + flow，精确 source/sink）**
```ql
/** E7a: global flow, precise source(ReadUint64 output) -> sink(cache op). */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import BiopsyASTModel
import BiopsyFlowModel

module BiopsyGlobalConfig implements DataFlow::ConfigSig {
  predicate isSource(DataFlow::Node source) {
    exists(FunctionCall r |
      isReadUint64Call(r) and r.getLocation().getFile().getBaseName() in [
        "rs_client_to_render_connection_stub.cpp",
        "rs_client_to_service_connection_stub.cpp"
      ] and
      source.asDefiningArgument() = r.getArgument(0))
  }
  predicate isSink(DataFlow::Node sink) {
    exists(FunctionCall s | isCacheOpCall(s) and sink = DataFlow::exprNode(s.getArgument(0)))
  }
}
module BiopsyGlobal = DataFlow::Global<BiopsyGlobalConfig>

from BiopsyGlobal::Node source, BiopsyGlobal::Node sink
where BiopsyGlobal::flow(source, sink)
select sink.getNode(), source, sink, "global flow: ReadUint64 output -> cache op"
```
`[src: ConfigSig/isSource/isSink/Global/flow 见官方数据流页"global data flow"；asDefiningArgument 见 BiopsyFlowModel.qll]`

- [ ] **Step 2: 跑（rosen+32G）**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e7a-global-flow.ql --label E7a-global-flow --ram 32768 --timeout 900
```
Expected: ok + 若干路径（含种子 1305→1310；可能含 RSImageCache 间接流）。仅 E7a 完成才进 E7b。

- [ ] **Step 3: Commit**
```bash
git add queries/e7a-* results/biopsy/E7a-* results/biopsy/matrix.csv && git commit -m "exp: E7a global flow (precise source/sink)"
```

---

## Task 12: E7b flowPath + E7c family（门控于 E7a）

**Files:**
- Create: `queries/e7b-global-flowpath.ql`, `queries/e7c-global-family.ql`

**Interfaces:**
- Consumes: E7a 完成且返回预期流。

- [ ] **Step 1: 写 E7b（同 E7a 配置 + PathGraph + flowPath + @kind path-problem）**
```ql
/**
 * @kind path-problem
 * @id g2d-sec/biopsy/e7b-global-flowpath
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import BiopsyASTModel
import BiopsyFlowModel

module BiopsyPathConfig implements DataFlow::ConfigSig {
  predicate isSource(DataFlow::Node source) {
    exists(FunctionCall r | isReadUint64Call(r) and source.asDefiningArgument() = r.getArgument(0))
  }
  predicate isSink(DataFlow::Node sink) {
    exists(FunctionCall s | isCacheOpCall(s) and sink = DataFlow::exprNode(s.getArgument(0)))
  }
}
module BiopsyPath = DataFlow::Global<BiopsyPathConfig>
import BiopsyPath::PathGraph

from BiopsyPath::PathNode source, BiopsyPath::PathNode sink
where BiopsyPath::flowPath(source, sink)
select sink.getNode(), source, sink, "path: ReadUint64 output -> cache op"
```
`[src: path query 4-column select + PathGraph + flowPath + @kind path-problem 见官方数据流页"Path query example"]`

- [ ] **Step 2: 写 E7c（放宽到 source/sink family：所有 ReadUint64 输出 → 所有 cache op）**——E7a 已是 family 形态，E7c 改为放宽 stub 范围到全 rosen。
```ql
// 同 E7a 但 isSource 去掉 file scope（全 rosen 库所有 ReadUint64 输出）
```
（完整代码：复制 e7a，删 isSource 中 file.getBaseName() in [...] 约束。）

- [ ] **Step 3: 跑 E7b/E7c**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e7b-global-flowpath.ql --label E7b-flowpath --ram 32768 --timeout 900
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e7c-global-family.ql --label E7c-family --ram 32768 --timeout 900
```
Expected: E7b 比 E7a 贵（路径解释额外成本）；E7c 因放宽更贵/可能 timeout unknown。`[src: 官方数据流页"global data flow ... requires significantly more time and memory"]`

- [ ] **Step 4: Commit**
```bash
git add queries/e7b-* queries/e7c-* results/biopsy/E7b-* E7c-* results/biopsy/matrix.csv && git commit -m "exp: E7b flowPath + E7c family (gated on E7a)"
```

---

## Task 13: E8 sameCaseBlock（AST 结构守卫，独立线）

**Files:**
- Create: `tests/e8a-toy-switch/test.cpp`, `tests/e8a-toy-switch.qlref`（或 `.ql`）
- Create: `queries/e8b-samecaseblock-rosen.ql`, `queries/e8c-samecaseblock-build.ql`

**Interfaces:**
- Produces: 证 sameCaseBlock 在 none vs build 库的表现差异根因（抽取覆盖/宏/switch-case 表示，非"none 保留 AST"）。

- [ ] **Step 1: 写 toy switch 正/负样本 + 查询**

`tests/e8a-toy-switch/test.cpp`:
```cpp
void f(int c) {
  switch(c) {
    case 1: { int a = 1; sinkA(a); break; }   // positive: sinkA in case 1
    case 2: { int b = 2; sinkB(b); break; }   // negative: sinkA NOT in case 2
  }
}
```
`tests/e8a-toy-switch.ql`（从上向下遍历，修复 build-mode 停在 IfStmt）:
```ql
import cpp
from SwitchStmt ss, SwitchCase sc, Stmt s
where
  ss.getEnclosingFunction().getName() = "f" and
  sc.getEnclosingStmt*() = ss and  // top-down: SwitchCase is descendant of SwitchStmt
  s.getEnclosingStmt*() = sc       // stmt inside this case
select sc.getLocation().getStartLine(), s.getLocation().getStartLine()
```
`[src: 自上向下遍历修复见 probe-failure-analysis §2.1 + better-utilization-plan §2B]`

- [ ] **Step 2: 建 toy mini-DB + 跑 E8a**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
codeql database create /tmp/opencode/e8-toy-db --language=cpp --build-mode=none \
  --source-root=tests/e8a-toy-switch --overwrite 2>&1 | tail -5
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /tmp/opencode/e8-toy-db --query tests/e8a-toy-switch.ql --label E8a-toy --timeout 120
```
Expected: ok + 多行（正负样本都该被遍历到）。`[src: codeql database create --build-mode=none 见官方 basic-query-for-cpp 页]`

- [ ] **Step 3: 写 E8b（rosen none）/E8c（build）同 case 查询**
```ql
// queries/e8b-samecaseblock-rosen.ql (and e8c identical, different DB)
import cpp
from SwitchStmt ss, SwitchCase sc, FunctionCall fc
where
  ss.getEnclosingFunction().getName() = "OnRemoteRequest" and
  sc.getEnclosingStmt*() = ss and
  fc.getEnclosingStmt*() = sc
select sc.getLocation().getStartLine(), fc.getLocation().getStartLine(), fc.getTarget().getName()
```
`[src: 同 E8a 遍历，应用到真实 stub]`

- [ ] **Step 4: 跑 E8b/E8c**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --query queries/e8b-samecaseblock-rosen.ql --label E8b-rosen --timeout 300
python3 /srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py \
  --db /srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db \
  --query queries/e8c-samecaseblock-build.ql --label E8c-build --timeout 300
```
Expected: 据实记录两库结果数差异；坐实"差异在抽取覆盖/宏/表示"而非简单 none vs build。`[src: 用户 E8 修正]`

- [ ] **Step 5: Commit**
```bash
git add tests/ queries/e8* results/biopsy/E8* results/biopsy/matrix.csv && git commit -m "exp: E8 sameCaseBlock (toy/rosen/build, independent of E6)"
```

---

## Task 14: P2 端到端黄金路径（胜出配置）

**Files:**
- Modify/assemble: 用 E1–E8 胜出配置在 rosen none 上跑完整 P0→Q1→Q2→Q3→Q4b。

**Interfaces:**
- Consumes: E1–E8 全部有结论。
- Produces: 一条端到端跑通种子的配置（配方雏形）。

- [ ] **Step 1: 从 matrix.csv 选胜出配置**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy
cat results/biopsy/matrix.csv
# 选: DB=rosen-none, ram=32768, per-pair, asDefiningArgument, 守卫法=正例 exists(若 E6-4 ok)/否则 AST sameCaseBlock
```

- [ ] **Step 2: 跑黄金路径（per-pair localTaint 种子 + 正例 exists effectiveGuard）**
```bash
RUN=/srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py
DB=/srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db
python3 $RUN --db $DB --query queries/e1-perpair-localtaint-seed.ql --label P2-seed-flow --ram 32768 --timeout 300
python3 $RUN --db $DB --query queries/e6-4-exists-effectiveguard.ql --label P2-positive-guard --ram 32768 --timeout 600
python3 $RUN --db $DB --query queries/e7a-global-flow.ql --label P2-global --ram 32768 --timeout 900
```
Expected: P2-seed-flow 连上（种子发现）；P2-positive-guard=1 行（正例守卫证明）；P2-global 若发现 RSImageCache 间接流则深模式价值兑现。

- [ ] **Step 3: Commit**
```bash
git add results/biopsy/P2-* results/biopsy/matrix.csv && git commit -m "exp: P2 end-to-end golden path (winning config)"
```

---

## Task 15: P3 阴性对照（胜出配置回放 build 库）

**Files:**
- Reuse: P2 胜出 query 文件。

**Interfaces:**
- Produces: 坐实根因=库规模（胜出配置在 110M build 仍超时）。

- [ ] **Step 1: 跑 build 库**
```bash
RUN=/srv/workspace/G2D-Sec/codeql-variant-hunting/scripts/run_biopsy_query.py
DB=/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db
python3 $RUN --db $DB --query queries/e1-perpair-localtaint-seed.ql --label P3-seed-flow-build --ram 32768 --timeout 900
python3 $RUN --db $DB --query queries/e6-4-exists-effectiveguard.ql --label P3-positive-guard-build --ram 32768 --timeout 900
```
Expected: timeout/unknown（坐实 110M 库上即使 per-pair + 32G + 正例 exists 仍不可行 → 根因=库非方法）。`[src: stress-test §5 已证 110M 上单对 IRGuards 30min 超时]`

- [ ] **Step 2: Commit**
```bash
git add results/biopsy/P3-* results/biopsy/matrix.csv && git commit -m "exp: P3 negative control (winning config on 110M build)"
```

---

## Task 16: 汇总交付物（配方 + 决策矩阵 + 生产 Q3 集合差策略）

**Files:**
- Create: `results/biopsy/recipe.md`

**Interfaces:**
- Consumes: matrix.csv 全部实验 + P2/P3 结论。
- Produces: 写入 skill 重写轮次的"正确用法配方"。

- [ ] **Step 1: 写 recipe.md（基于 matrix.csv 实测，不臆测）**

模板：
```markdown
# CodeQL 正确用法配方（穿刺实验结论）

## 1. 库选型
[据 E1/E2/P3 实测填：rosen none(1M) 可行；graphic2d build(110M) 不可行]

## 2. 内存
[据 E2 实测：--ram=32G 对小库差异 X%；对大库仍 timeout]

## 3. scope
[据 E3 实测：per-pair vs 全函数差距]

## 4. source 建模
[据 E4 实测：asDefiningArgument 正解，asExpr 语义错误]

## 5. 方法树（localFlow/localTaint）
[据 E5a-d 实测填各形状命中]

## 6. 守卫法
- 正例 exists effectiveGuard：[E6-4/E6-5 实测]
- testIsTrue 必验：[E6-1/E6-5c 实测]
- 负向 not exists：[E6-6 实测，可行性]
- 生产 Q3 策略：全候选 − 已证 guarded 候选 = guard unresolved（避免逐候选 not exists）
  [src: 用户生产 Q3 集合差策略]

## 7. 全局流
- flow：[E7a 实测]
- flowPath：[E7b 实测，仅 E7a 通过才用]
- 深模式价值：[RSImageCache 间接流是否被发现]

## 8. sameCaseBlock（AST 兜底）
[据 E8 实测：none vs build 差异根因]

## 9. 决策矩阵
[粘贴 matrix.csv]

## 10. 阴性对照
[据 P3：根因=库规模非方法]
```
`[src: 所有结论必须 cite matrix.csv 的 label，禁止臆测]`

- [ ] **Step 2: Commit + 同步到 dev skill docs**
```bash
cd /srv/workspace/G2D-Sec/hunts/codeql-biopsy && git add results/biopsy/recipe.md && git commit -m "docs: biopsy recipe + decision matrix (deliverable)"
# recipe.md 是后续 skill 重写轮次的输入
```

---

## Self-Review（计划完成后自检）

1. **Spec 覆盖：** E0(Task1)、E1+E2(Task2)、E3(Task3)、E4(Task4)、E5a-d(Task5)、E6-0(Task6)、E6-1..3(Task7)、E6-4(Task8)、E6-5(Task9)、E6-6(Task10)、E7a(Task11)、E7b/c(Task12)、E8a-c(Task13)、P2(Task14)、P3(Task15)、配方(Task16)——spec §5 全覆盖。✓
2. **占位扫描：** Task 5 E5b/c 形状若 rosen 无需自造 cpp（已在 step 标注回退）；Task 12 E7c 完整代码省略为"复制 e7a 删一行"——已给完整改法非占位。无 TBD/TODO。✓
3. **类型一致：** `isReadUint64Output/asDefiningArgument/effectiveGuard/getGuardCheckedValue/isOwnershipGuardCondition` 在 Task 0 定义、Task 1–14 引用名一致。✓
4. **指令不猜测：** 每个 QL API 与 CLI flag 均标 `[src:]`。✓
