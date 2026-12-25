# PulseX · 受控式商机投决引擎

> **不卖报告，卖一份可以下注、可以验证、可以复盘的判决书 —— Investment Case。**
>
> 状态：`M0 工程基座`（本地开发栈已可一键启动，业务代码从 M1 起逐步加入）· 设计基线 `v1.1`（2026-12-16）

---

## 一、PulseX 是什么

PulseX 是一个**受控式商机投决引擎**：用户提交一个已经看中的候选商品（链接 / ASIN、目标售价带、采购地、可用预算），系统在严格的时间与成本上限内完成取证、五路研究、确定性算账、同维质证与成文，交付一份 **Investment Case（投资判决书）**。

它服务的是有中国供应链资源、面向美国市场、正在为一个新品投入首批资金（示例量级 `$10k–$50k`，外加 3–6 个月）的跨境卖家、小品牌与贸易商。他们不缺数据后台，也不缺一份「市场很有潜力」的报告；他们缺的是对一笔真金白银投入的**判决**，以及**最便宜的证伪方式**。

一份 Investment Case 必须回答**六问**：

| 维度 | 关键问题 |
| --- | --- |
| `q_demand` 需求 | 真的有人愿意买吗？ |
| `q_competition` 竞争 | 凭什么能赢？ |
| `q_supply` 供应 | 供应链与合规撑得住吗？ |
| `q_cost` 成本 | 到岸成本到底是多少？ |
| `q_profit` 盈利 | 每留存一件能赚多少？ |
| `q_risk` 风险 | 什么情况会亏、会停？ |

并给出**四结论**：
① 已获证据支持的条件 · ② 尚未验证的条件（Unknown Register）· ③ 下一步最值得花钱验证什么（Next Spend）· ④ 什么情况下停止投入（kill criteria）。

### 四个判决词（verdict）

| 判决词 | 含义 | 用户下一步 |
| --- | --- | --- |
| **Proceed** | 全部决定性硬 Gate 通过、分数可用且达标、无 verdict-relevant 未知 | 批准进入下一阶段（打样 / 小批） |
| **Validate-first** | 方向成立，但存在**能被便宜实验证伪**的关键未知 | 执行预注册的最小验证实验 |
| **Pass** | 有证据表明不该投 | 止损 |
| **Insufficient Evidence** | 证据不足以做任何判决（「证据不足」是一等公民） | 补齐最小证据清单或关闭 |

> 判决词（系统的）与用户决定（`approve_next_stage` / `stop` / `hold` / `request_evidence`）是两套独立词表；`Pass ≠ stop`。

---

## 二、为什么是「受控」多 Agent

设计从「尚舆 · 受控式多-Agent 舆情研判系统」的复盘里蒸馏出**受控研判六律**，作为 PulseX 的底座公理：

| 法则 | 一句话 |
| --- | --- |
| **L1 契约同构** | 跨角色不在聊天里对齐，在固定维度契约（**IC-1**）上对齐；Producer 只能填固定 key |
| **L2 证据先于生成** | 确定性通道先检索/计算，LLM 只在证据集内归纳；无证据显式 `Unknown` |
| **L3 同维配对与受控质证** | 独立来源异步产出同一 key，由不生产事实的 Adjudicator 裁决；**冲突永不覆盖** |
| **L4 确定性优先与不可补偿 Gate** | 数字归确定性引擎（Economics Engine / 评分规则）；任一硬 Gate 失败不可被高分补偿 |
| **L5 三通道分离与受控恢复** | 命令 / 进度信号 / 产物分离；一切运行态持久化、可重放、可恢复 |
| **L6 负面清单、版本链与诚实边界** | 每个角色明确「不允许做什么」；每次判断绑定版本链；未知与缺口必须显式 |

三条让 LLM 让位的红线：**数字由确定性代码算、Gate 由确定性规则判、判决骨架由确定性渲染器组装**；LLM 只写有证据约束的定性叙述。发布前通过四类校验器（Schema / Citation / Number / Red-line），任一失败拒发。

同时继承了七条硬红线（H1–H7）：状态外置与可恢复、错误必达与故障隔离、原文不可变与证据可追溯、骨架确定性与数值校验、启动自检与显式装配、单一事实源与契约测试、默认安全与租户隔离。

> 工程实践上同样借鉴了「多 Agent 必须受控」的经验：**注册表化**（Agent / 工作流 / 工具版本化注册）、**工具白名单 + 风险分级**、**人工审批闸门**（副作用先出草稿、审批后才落正式库）、**checkpointer 持久化状态**（`thread_id` 断点续跑、人工中断可恢复）。

---

## 三、端到端主链路 N0–N9

```mermaid
flowchart LR
  N0["N0 立案与范围界定"] --> N1["N1 实体归一"]
  N1 --> N2["N2 取证入库"]
  N2 --> N3["N3 五路并行研究"]
  N3 --> N4["N4 确定性算账"]
  N4 --> N5["N5 同维配对与质证"]
  N5 --> N6["N6 成文与校验"]
  N6 --> N7["N7 人工审议与签批"]
  N7 --> N8["N8 最小验证实验"]
  N8 --> N9["N9 结果对账与校准"]
  N9 -. "Outcome 回流" .-> N0
```

| 阶段 | 做什么 | 权威产物 |
| --- | --- | --- |
| N0 | 立案与范围界定（意图、预算、期限） | IntentSpec、ResearchRun、case_id |
| N1 | 实体归一与同款图谱 | ProductEntity、MatchCandidate |
| N2 | 多源取证与入库（原文快照、哈希、使用权） | RawSnapshot、EvidenceItem、CoverageReport |
| N3 | 五路并行研究（市场/竞品/商品/消费者/供应链） | 各 section findings |
| N4 | 确定性算账（到岸成本、三情景、敏感性） | EconomicsModel（版本化） |
| N5 | 同维配对与受控质证 | SectionJudgement、ConflictRecord、OpportunityAssessment |
| N6 | 成文与四类校验 | InvestmentCase（IC-1，版本化不可变） |
| N7 | 人工审议与签批 | DecisionRecord（在险金额 + 责任人） |
| N8 | 预注册最小验证实验 | Experiment（hypothesis / budget / 成功线 / kill criteria） |
| N9 | 结果对账、校准与进化 | OutcomeReport、校准记录、Memory 新版本 |

**北极星**：`Validated Opportunity ROI`（实验产生的增量贡献利润 ÷ 实验总投入）。护栏：在险资本、假放行率、证据可追溯覆盖率、立案到可判断时延、单案成本上限。

---

## 四、V1 技术架构（冻结选型）

| 层 | 选型 | 职责 |
| --- | --- | --- |
| 前端工作台 | Next.js + TypeScript | 立案 / Run Console / Case Review / Decision / Experiment & Outcome / Ledger；SSE 可重连续传 |
| 后端 | Python 3.13 + FastAPI + Pydantic | 模块化单体；契约即模型 |
| Agent 运行时 | LangGraph（**仅 Agent 有界子图**，带 checkpointer） | 单个 Agent 的一次有界推理，`thread_id = run_id:task` |
| 长流程 | Temporal | ResearchRun 生命周期、重试、定时、人工信号、补偿；阶段状态的唯一权威 |
| OLTP | PostgreSQL（每表 `tenant_id` + RLS） | 领域聚合、Outbox、事件日志；本地实例另开 `pulsex_checkpoints` 库存 checkpointer |
| 缓存 | Redis | 缓存 / 限流 / LLM 请求哈希幂等缓存 |
| 分析 | ClickHouse | 时序观测、成本台账、校准统计、Benchmark 结果 |
| 对象存储 | S3 + Parquet | RawSnapshot、Artifact、导出、Eval 数据集（内容寻址、不可变） |
| 检索 | OpenSearch | 商品 / 评论 / 证据全文与混合检索（不引独立向量库） |
| 队列 | SQS + DLQ | 异步解耦与削峰（至少一次 + 幂等消费） |
| 数据编排 | Dagster | 连接器调度、日批、回填 |
| 可观测 | OpenTelemetry + Grafana | Trace / 指标 / 成本（`OTEL_SERVICE_NAME=pulsex`） |
| 部署 | ECS Fargate | API / Worker / Connector 进程；不上 Kubernetes、不拆微服务 |

架构总览图：[`docs/pulsex-technical-architecture.svg`](docs/pulsex-technical-architecture.svg)（六平面 + 主链 N0–N9 + 底座六律）。

> 本地开发栈目前只起 **PostgreSQL 18.7（含 pgvector）+ Redis 8.12**（见下文「本地开发」）；Temporal / ClickHouse / OpenSearch 等按里程碑 M1–M3 逐步加入。MySQL 不在 PulseX 选型内。

---

## 五、仓库结构

```text
PulseX/
├── api/                       # Python 后端（uv 项目根，唯一 Python 项目管理点）
│   ├── pyproject.toml         # 依赖 / dev 组 / pytest / ruff / mypy 配置
│   ├── uv.lock
│   └── app/                   # FastAPI 应用（骨架；业务代码按里程碑加入）
│       ├── main.py
│       ├── observability.py
│       ├── api/routes/health.py
│       ├── core/config.py
│       └── db/{base,session}.py
├── web/                       # Next.js 工作台（M6 起，占位）
├── deploy/postgres/           # 本地 PostgreSQL 首次初始化脚本（建 checkpoints 库）
├── docker-compose.yml         # 本地基础设施栈（OrbStack 统一治理）
├── .env.example               # 环境变量键名模板（真实 .env 不入库）
└── docs/                      # 设计文档（本地资料，不随公开仓库发布）
```

---

## 六、本地开发（Quick Start）

**前置**：macOS arm64 + [OrbStack](https://orbstack.dev)（Docker）、[uv](https://docs.astral.sh/uv/)、Node.js（`web/` 启用后）。

```bash
# 1. 环境变量（.env 已被 git 忽略，填入真实随机密钥）
cp .env.example .env

# 2. 启动本地基础设施栈（PostgreSQL + Redis）
docker compose up -d --wait

# 3. 安装后端依赖（api/ 为 uv 项目根）
cd api && uv sync
```

### 本地端口与凭据约定

宿主 `5432 / 3306` 常被本机原生 PostgreSQL / MySQL 占用，且需与其他本地栈错开，因此本栈统一改用：

| 服务 | 容器 | 宿主端口 | 库 / 用户 | 说明 |
| --- | --- | --- | --- | --- |
| PostgreSQL 18.7 + pgvector 0.8.7 | `pulsex-postgres` | `127.0.0.1:15433` | 库 `pulsex` + `pulsex_checkpoints`，用户 `pulsex` | 业务库与 LangGraph checkpointer 分开 |
| Redis 8.12.0 | `pulsex-redis` | `127.0.0.1:16379` | 密码鉴权（`REDIS_PASSWORD`） | 缓存 / 限流 / 幂等缓存 |

- 所有端口只绑定 `127.0.0.1`；镜像使用精确补丁版本；数据卷按主版本命名（`pulsex-pg-data-v18` / `pulsex-redis-data-v8`）。
- 真实密码只在本地 `.env` / `api/.env` 中，仓库里只有 `.env.example` 与 `api/.env.example` 占位符。
- 完整部署细节与验收清单见本地 `myself_problem/前置项目部署.md`（不随公开仓库发布）。

### 常用命令

```bash
docker compose ps                    # 查看状态
docker compose logs -f postgres      # 日志
docker compose down                  # 停止（保留数据卷）
docker compose down -v               # 清空本地数据（慎用）

# 连接 PostgreSQL（从 .env 读取凭据）
set -a; source .env; set +a
PGPASSWORD="$POSTGRES_PASSWORD" psql -h "$POSTGRES_HOST" -p "$POSTGRES_PORT" \
  -U "$POSTGRES_USER" -d "$POSTGRES_DB"

# 进入 Redis
docker exec -it pulsex-redis sh -c 'redis-cli -a "$REDIS_PASSWORD"'

# 后端（app/main.py 就绪后）
cd api && uv run uvicorn app.main:app --reload --port 8000
```

---

## 七、里程碑（16 周框架，节选）

| 里程碑 | 内容 | 退出条件（摘要） |
| --- | --- | --- |
| **M0 工程基座 + 设计冻结** | 仓库、CI/CD、配置与迁移、日志/Trace 骨架、租户骨架、IC-1 契约 v1 | 可启动、可测试、可部署；契约测试框架可运行 |
| **M1 数据地基** | Source Registry、连接器、Raw Zone、Evidence Registry、实体匹配 v0 | 真实数据可采集、可追溯、可查询 |
| **M2 核心领域服务** | 十个 Bounded Context、Economics Engine v1、IC-1 存储与版本 | 公式回归 100%；同输入重算一致 |
| **M3 研究运行时** | Temporal（N0–N6）、LangGraph 子图、Outbox + 事件日志、SSE、Tool Gateway、Budget Guard | 一次 Run 端到端跑通；杀 worker 可从检查点恢复 |
| **M4 研究智能** | 5 个领域 Agent + 9 个 V1 技能、Adjudicator | 结构化证据绑定 Artifact；零裸数字 |
| **M5 机会与经济** | Opportunity Engine、Case Renderer + 四校验器、N8/N9 | Gate / 分数 / 判决一致；判决矩阵全覆盖 |
| **M6 产品工作台** | 3 屏核心闭环：立案 → 诊断/签批 → 实验回执 | 真实用户可独立完成闭环 |
| **M7 质量与试点** | B1–B6 评测、安全套件、并发压测、内部共创与外部试点 | 至少 1 个预注册实验启动；W18 前回写真实 Outcome |

---

## 八、文档说明

- **设计主文档（v1.1）**：设计公理、领域模型、N0–N9、Agent Team、确定性引擎、学习闭环、技术架构、里程碑与风险清单
- **业务基座手册**：PulseX 要回答的问题、产物形态与不可让渡的判断
- **技术架构总览图（A3）**：六平面 + 端到端主链 + 底座六律
- **本地环境部署与验收笔记**：OrbStack 栈、端口避让、文件清单、实测记录与验收清单

> 以上文档及学习笔记保存在本地 `docs/`、`myself_problem/`，已通过 `.gitignore` 排除，不随公开仓库发布。

---

## 九、当前进度

- [x] 设计基线 v1.1 完成（含对抗性评审修订）
- [x] M0 工程骨架：`api/` 目录结构、`api/pyproject.toml` + `uv.lock`、本地 OrbStack 栈（PostgreSQL 18.7 + Redis 8.12）与端到端连通性验证
- [ ] M0 余项：CI/CD、Alembic 迁移、health 路由、配置中心与 OTel 骨架
- [ ] M1–M7：按上表推进

---

## 十、说明

- 本仓库为个人学习与工程实践项目，设计文档与代码持续演进中。
- 任何密钥、口令、真实用户数据都不进入代码与仓库；本地 `.env` 已被忽略。
