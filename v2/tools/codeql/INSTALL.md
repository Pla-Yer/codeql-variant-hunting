# CodeQL + ql-mcp 安装指南

> 在新环境中从零安装 CodeQL CLI 与 codeql-development-mcp-server(含 schema patch),使 opencode 能通过 MCP 调用 65 个 CodeQL 开发工具。
>
> 本目录的脚本与文档自包含,可独立于 G2D-Sec 主仓库使用。

---

## 一、已验证版本(2026-08-04)

| 组件 | 版本 | 来源 | 本机路径(参考) |
|------|------|------|------------------|
| CodeQL CLI | 2.26.1 | github.com/github/codeql-cli-binaries | `/opt/codeql/2.26.1/codeql/` |
| codeql-development-mcp-server | 2.26.2 | npm | `/root/.local/lib/node_modules/codeql-development-mcp-server/` |
| Node.js(运行 server) | v25.9.0 | nodejs.org unofficial build | `/opt/node-v25.9.0-linux-x64/` |
| npm | 11.12.1(v25 自带) | 随 Node | — |
| patch | 一行(见 §五) | 本目录 | `dist/codeql-development-mcp-server.js` 第 ~194709 行 |

**Node 版本要求**: `package.json` 声明 `"node": "^24.15.0 || >=26.0.0"`。v25.9.0 实测可用(npm 默认不强制 engine-strict)。新环境推荐安装 **Node v24 LTS**(满足 `^24.15.0`,更稳定),v25.9.0 亦可。

---

## 二、前置条件

- Linux x86_64
- 有 root / sudo 权限(写入 `/opt`、配置全局 npm)
- 可访问:GitHub releases、nodejs.org、npm registry
- 已安装 opencode(若要用 MCP 集成)

---

## 三、步骤 1:安装 CodeQL CLI

### 3.1 下载并解压

```bash
# 选一个安装根(下文以 /opt/codeql 为例)
CODEQL_VERSION="2.26.1"
mkdir -p /opt/codeql
cd /opt/codeql

# 下载 linux64 bundle(约 700MB)
curl -L -o codeql-bundle.tar.gz \
  "https://github.com/github/codeql-cli-binaries/releases/download/codeql-bundle-${CODEQL_VERSION}/codeql-bundle-linux64.tar.gz"

# 解压(会生成 /opt/codeql/<version>/codeql/ 目录)
tar -xzf codeql-bundle.tar.gz
rm codeql-bundle.tar.gz
```

> 其他版本: https://github.com/github/codeql-cli-binaries/releases
> 替代版本只需改 `CODEQL_VERSION`。patch 与 CodeQL CLI 版本无关(它只 patch MCP server 的 dist 文件)。

### 3.2 加入 PATH

写入 `~/.bashrc`(或 `~/.profile`):

```bash
echo 'export PATH=/opt/codeql/2.26.1/codeql:$PATH' >> ~/.bashrc
source ~/.bashrc
```

若版本会变,可用通配:

```bash
echo 'export PATH=/opt/codeql/$(ls /opt/codeql | sort -V | tail -1)/codeql:$PATH' >> ~/.bashrc
```

### 3.3 验证

```bash
codeql version
# 期望: CodeQL command-line toolchain release 2.26.1.
```

---

## 四、步骤 2:安装 Node.js

### 4.1 下载并解压

**选项 A:Node v24 LTS(推荐,满足 engines 约束)**

```bash
# 前往 https://nodejs.org/dist/ 选最新的 v24.x.x
NODE_VERSION="v24.x.x"   # 替换为实际最新
mkdir -p /opt
cd /opt
curl -L -o node.tar.gz "https://nodejs.org/dist/${NODE_VERSION}/node-${NODE_VERSION}-linux-x64.tar.gz"
tar -xzf node.tar.gz
rm node.tar.gz
# 结果: /opt/node-${NODE_VERSION}-linux-x64/
```

**选项 B:Node v25.9.0(本机实测版本,来自 unofficial builds)**

```bash
NODE_VERSION="v25.9.0"
mkdir -p /opt
cd /opt
curl -L -o node.tar.gz "https://nodejs.org/download/release/${NODE_VERSION}/node-${NODE_VERSION}-linux-x64.tar.gz"
tar -xzf node.tar.gz
rm node.tar.gz
# 结果: /opt/node-v25.9.0-linux-x64/
```

### 4.2 (可选)设为默认 node

```bash
echo "export PATH=/opt/node-v25.9.0-linux-x64/bin:\$PATH" >> ~/.bashrc
source ~/.bashrc
node --version   # v25.9.0
```

> 本机默认 PATH 上的 node 是 v18.17.1(太旧,不满足 engines)。opencode MCP 配置会显式指向 v25 的 node,所以默认 PATH 上的 node 版本不强制要求。但建议把满足要求的 node 也放上 PATH,方便手动调试。

---

## 五、步骤 3:配置 npm 全局前缀

ql-mcp server 通过 `npm install -g` 安装。需先配置全局前缀,使其装到可写目录(本机用 `/root/.local`)。

### 5.1 编辑 `~/.npmrc`

```bash
# 全局前缀:npm install -g 装到 /root/.local/{lib/node_modules,bin}
npm config set prefix /root/.local

# (可选)用国内镜像加速(本机用华为云镜像,新环境可改用 npmjs 官方)
npm config set registry https://repo.huaweicloud.com/repository/npm/
# 或官方:
# npm config set registry https://registry.npmjs.org/

npm config set strict-ssl false   # 镜像自签证书时需要
```

或直接编辑 `~/.npmrc`:

```ini
prefix=/root/.local
registry=https://registry.npmjs.org/
strict-ssl=false
```

### 5.2 确保全局 bin 在 PATH

```bash
echo 'export PATH=/root/.local/bin:$PATH' >> ~/.bashrc
source ~/.bashrc
```

### 5.3 验证

```bash
npm config get prefix        # /root/.local
npm root -g                  # /root/.local/lib/node_modules
```

---

## 六、步骤 4:安装 ql-mcp server

```bash
npm install -g codeql-development-mcp-server
```

验证:

```bash
# 版本
npm ls -g codeql-development-mcp-server
# 应显示 codeql-development-mcp-server@2.26.2

# 入口文件存在
ls -l $(npm root -g)/codeql-development-mcp-server/dist/codeql-development-mcp-server.js
```

---

## 七、步骤 5:应用 schema patch(关键)

### 7.1 为什么需要 patch

server 的 `registerCLITool()` 调用 `buildEnhancedToolSchema(inputSchema)`,后者把 raw Zod shape 包成 `ZodEffects`(`.passthrough().transform()`)。`zod-to-json-schema` 无法解包 ZodEffects → 输出空 schema `{properties:{}, additionalProperties:false}`。

后果:**24 个 CLI 包装工具**(`codeql_bqrs_info`、`codeql_query_compile`、`codeql_query_run`、`codeql_database_analyze` 等)的 schema 为空,MCP 框架执行 `additionalProperties:false`,阻止调用者传任何参数,全部不可用。

### 7.2 一行修复

```diff
- const enhancedSchema = buildEnhancedToolSchema(inputSchema);
+ const enhancedSchema = inputSchema;
```

位于 `dist/codeql-development-mcp-server.js` 第 ~194709 行。raw shape 直接传给 `getZodSchemaObject()`,正确生成 `z.object(shape)`,JSON Schema 转换器输出正确 properties。

**代价**:丢失 `buildEnhancedToolSchema` 的属性名纠错(如 `File` → `file`),但 MCP 客户端应用 schema 定义的精确名,不影响功能。

### 7.3 用本目录脚本应用(推荐)

```bash
cd <本 tools 目录>
./setup-ql-mcp.sh          # 一键:验证 node → 确认已装 → 应用 patch → 验证
./setup-ql-mcp.sh --check  # 仅状态检查
```

脚本会:
1. 自动用 `npm root -g` 检测 dist 文件路径(无需硬编码)
2. 备份原文件为 `.bak`
3. 执行 sed 替换
4. 验证 patch 成功

### 7.4 手动应用(备选)

```bash
# 方法 A:用 patch 脚本(自动检测路径)
QL_MCP_DIST=$(npm root -g)/codeql-development-mcp-server/dist/codeql-development-mcp-server.js \
  ./patch-ql-mcp-schema.sh

# 方法 B:用 standalone diff
PKG=$(npm root -g)/codeql-development-mcp-server
cd "$PKG" && patch -p1 < /path/to/ql-mcp-schema-fix.patch
```

### 7.5 验证 patch

```bash
./patch-ql-mcp-schema.sh --check
# 期望: PATCHED (fix applied)
```

> 若显示 `UNPATCHED` → 运行 `./patch-ql-mcp-schema.sh` 应用
> 若显示 `UNKNOWN` → server 版本变了,目标行已不匹配(可能上游已修复,见 §十二)

---

## 八、步骤 6:配置 opencode MCP 集成

### 8.1 编辑 opencode 配置

配置文件: `~/.config/opencode/opencode.json`

在 `mcp` 块加入 `ql-mcp`:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "ql-mcp": {
      "type": "local",
      "command": [
        "/opt/node-v25.9.0-linux-x64/bin/node",
        "/opt/node-v25.9.0-linux-x64/lib/node_modules/npm/bin/npx-cli.js",
        "-y",
        "codeql-development-mcp-server"
      ],
      "enabled": true
    }
  }
}
```

> 把 node / npx-cli.js 路径换成你实际安装的版本。`npx -y` 会解析到全局已装(已 patch)的 `codeql-development-mcp-server`,无需额外下载。

### 8.2 验证

重启 opencode 会话后,MCP 应列出 65 个 ql-mcp 工具(`codeql_query_compile`、`codeql_bqrs_info` 等),且 24 个 CLI 工具有正确 schema(非空 properties)。

---

## 九、步骤 7:环境变量(可选,扩展工具覆盖)

部分工具依赖环境变量:

```bash
# list_codeql_databases 需要
export CODEQL_DATABASES_BASE_DIRS=/path/to/codeql-dbs

# list_query_run_results 需要
export CODEQL_QUERY_RUN_RESULTS_DIRS=/tmp/ql-results

# 加入 ~/.bashrc 持久化
echo 'export CODEQL_DATABASES_BASE_DIRS=/path/to/codeql-dbs' >> ~/.bashrc
```

> 不设也能用大部分工具——`register_database` + `read_database_source` 直接传 `databasePath` 参数即可,不依赖环境变量。详见 `ql-mcp-playbook.md` §五。

---

## 十、验证清单(从零安装后逐项确认)

```bash
# 1. CodeQL CLI
codeql version                                    # → 2.26.1

# 2. Node(满足 v24.15+)
node --version                                   # → v24.x.x 或 v25.9.0

# 3. npm 前缀
npm config get prefix                             # → /root/.local

# 4. server 已装
npm ls -g codeql-development-mcp-server          # → 2.26.2

# 5. patch 已应用
./patch-ql-mcp-schema.sh --check                 # → PATCHED (fix applied)

# 6. opencode MCP 可见工具(重启 opencode 后)
#    期望 65 个 ql-mcp 工具,0 个空 schema

# 7. 端到端(可选)
#    codeql_query_compile(query=<test.ql>) 应成功(patch 前 schema 为空会报 "must have required property")
```

---

## 十一、一键安装(全流程)

若已备好 CodeQL CLI、Node、npmrc,可一条命令完成步骤 4+5:

```bash
cd <本 tools 目录>
npm install -g codeql-development-mcp-server && ./patch-ql-mcp-schema.sh
```

或直接用 setup 脚本(包含 node/npm/codeql 检测 + 安装检测 + patch + 验证):

```bash
./setup-ql-mcp.sh            # 全流程(不含 CodeQL CLI / Node 安装)
./setup-ql-mcp.sh --repatch # npm update 后仅重打 patch
```

---

## 十二、维护

### 12.1 npm update 后必须重新 patch

`npm update codeql-development-mcp-server`(或重装)会覆盖 dist 文件,patch 失效,24 个工具 schema 重新变空。

```bash
# 检查
./patch-ql-mcp-schema.sh --check

# 重新应用
./patch-ql-mcp-schema.sh
# 或
./setup-ql-mcp.sh --repatch
```

### 12.2 升级 server 版本

若安装更新版本的 server:
1. 先 `--revert` 回退旧 patch(或直接重装,npm 会覆盖)
2. 重新 `npm install -g codeql-development-mcp-server`
3. 运行 `./patch-ql-mcp-schema.sh`
4. 若脚本报 `UNKNOWN (line not found)`:上游可能已修复此 bug,或代码结构变了。检查 `buildEnhancedToolSchema` 调用是否还在;若上游已修,则无需 patch。

### 12.3 上游 bug 状态

- 仓库: https://github.com/advanced-security/codeql-development-mcp-server
- Bug 位置: `src/lib/tool-schema.ts` 的 `buildEnhancedToolSchema()`
- 根因: `z.object(shape).passthrough().transform()` 包裹 raw shape,`zod-to-json-schema` 无法解包 ZodEffects

---

## 十三、故障排查

| 现象 | 原因 | 解决 |
|------|------|------|
| `must have required property 'X'` | patch 未应用或被 npm update 覆盖 | `./patch-ql-mcp-schema.sh` |
| `No database base directories configured` | `CODEQL_DATABASES_BASE_DIRS` 未设 | 设环境变量,或用 `register_database` |
| `could not resolve module cpp` | `codeql_lsp_diagnostics` 只接受内联 `ql_code`,不能解析 import | 改用 `codeql_lsp_document_symbols` 或 `codeql_query_compile` |
| `Missing required parameter: '<input>'` | `codeql_generate_log-summary` handler bug(与 patch 无关) | bash 直接跑 `codeql generate log-summary <file>` |
| `UNKNOWN (line not found)` | server 版本变了 | 见 §12.2 |
| npx 下载了未 patch 的副本 | npx 缓存或网络问题 | 确认全局已装且已 patch;opencode 配置显式指向全局 node+npx |

详见 `ql-mcp-playbook.md` §四(已知问题)与 §八(反模式)。

---

## 十四、本目录文件说明

| 文件 | 作用 |
|------|------|
| `INSTALL.md` | 本文档——全流程安装指南 |
| `setup-ql-mcp.sh` | 一键脚本:检测 node/npm/codeql → 确认 server 已装 → 应用 patch → 验证。`--check`/`--repatch`/setup。幂等。 |
| `patch-ql-mcp-schema.sh` | patch 应用器:自动检测 dist 路径(`npm root -g`),`--check`/`--revert`/`--where`/apply。支持 `QL_MCP_DIST` 覆盖。 |
| `ql-mcp-schema-fix.patch` | standalone 便携 diff(a/b 路径,`patch -p1` 从包根目录应用) |
| `ql-mcp-playbook.md` | 65 工具参考手册:工具清单、根因、CLI 工作流、7 个高价值用例、验证结果、维护说明 |

### 脚本依赖关系

```
setup-ql-mcp.sh
  └─ 调用 patch-ql-mcp-schema.sh (同目录,SCRIPT_DIR 解析)
       └─ patch 目标: $(npm root -g)/codeql-development-mcp-server/dist/codeql-development-mcp-server.js
```

`setup-ql-mcp.sh` 通过 `SCRIPT_DIR` 自动定位同目录的 `patch-ql-mcp-schema.sh`,所以只要两个脚本放一起就能用,不依赖固定路径。

---

## 附:本机参考配置(2026-08-04 实测)

**PATH(~/.bashrc)**:
```bash
export PATH=/opt/codeql/2.26.1/codeql:$PATH
export PATH=/root/.local/bin:$PATH
export PATH=/opt/node-v25.9.0-linux-x64/bin:$PATH   # 可选;opencode 配置已显式指向
```

**~/.npmrc**:
```ini
registry=https://repo.huaweicloud.com/repository/npm/
prefix=/root/.local
strict-ssl=false
lockfile=false
```

**~/.config/opencode/opencode.json (ql-mcp 段)**:
```json
"ql-mcp": {
  "type": "local",
  "command": [
    "/opt/node-v25.9.0-linux-x64/bin/node",
    "/opt/node-v25.9.0-linux-x64/lib/node_modules/npm/bin/npx-cli.js",
    "-y",
    "codeql-development-mcp-server"
  ],
  "enabled": true
}
```

**实测结果**: 65 工具 / 0 空 schema / 38 工具功能验证通过 / 1 handler 级 bug(`codeql_generate_log-summary`,与 patch 无关)。详见 `ql-mcp-playbook.md` §十二。
