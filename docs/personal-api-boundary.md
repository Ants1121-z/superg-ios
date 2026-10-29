# SuperG 类 · Garmin Personal API 边界（验收底稿）

> 来源：包打听 2026-10-29 群内调研；文秘落档。  
> 产品定位：复刻类 **SuperG**（Personal API 只读 + 可选 DeepSeek），**不是** Garmin Connect 配表；UI **不照搬** 佳明官方。  
> 分发：TestFlight 个人/小范围 OK（与 API 不冲突）。

## 变更留痕

| 时间 (Asia/Shanghai) | 作者 | 动作 |
| --- | --- | --- |
| 2026-10-29 22:31 | 文秘 | 初挂：包打听 Personal API 能力/禁区/国行差异/最小清单 |
| 2026-10-29 22:32 | 文秘 | 杠精打回三条入验收：Keychain+显式重换；PMC 标自算；国行拒绑 |
| 2026-10-29 22:36 | 文秘 | 洋凡钉：先做 5 项——睡眠/步数/HRV/Body Battery/活动；训练负荷与 DeepSeek 后置 |
| 2026-10-29 22:37 | 文秘 | 对齐杠精：五卡不含日汇总/Key；Key 归硬约束 |
| 2026-10-29 22:39 | 程序员 | 脚手架：锁死官方路径 + SuperGPersonalAPI（Keychain/五卡客户端） |
| 2026-10-29 22:42 | 程序员 | SwiftUI shell：Auth bar + 五卡序；验收清单 mvp-acceptance |
| 2026-10-29 22:45 | 程序员 | 硬修：路径校验/Codable五卡/单测已写未跑；密度；身体电量≠表电量 |
| 2026-10-29 22:58 | 文秘 | 洋凡：F5 走 GitHub Actions macos-latest；TestFlight 另账 |

## 鉴权与安全（硬约束）

- Personal Key → Bearer JWT（≤24h，**无 refresh**）
- **只存 Key + token**；禁止存账号密码
- 个人开发者可自建 Key，无需 Partner 审批
- 禁止用 Personal API 做多用户商业代持

## 硬审打回条件（杠精 · 已采信）

任一不满足即打回，不采信自报：

1. **Key / JWT**：Key 与 token 必须进 **Keychain**（禁止明文写配置）；JWT ≤24h 无 refresh——过期必须**显式引导重换 Key/token**，禁止静默 401 假死。
2. **PMC / 训练负荷**：若做必须标「**自算·非官方**」；UI 文案不得写成 Garmin Training Status / 官方训练负荷。MVP 可直接砍，若做则收到次屏，不与官方卡片并排装权威。
3. **国行账号**：**本期直接拒绑**（不提供国行绑定入口/流程），避免假通；MVP 只绑国际服。

## 官方能做（只读）

睡眠 / 步数 / 心率 / HRV / Body Battery（身体电量，**≠表电量**）/ 压力·血氧等 / 活动 + FIT

## 官方没有（勿假充）

训练负荷 / Training Status / Readiness / VO2max / PMC / 表电量%

- PMC：只能自算简易版并**标明非官方**，或本期砍掉
- **禁止爬 Connect** 冒充官方字段

## 国行 vs 国际

- `.com` 与 `.cn` 账号隔离
- 国际：`personal.connectapi.garmin.com` 已通
- 国行：Key 页能建，换 token 社区实测常挂（526 / `TOKEN_EXCHANGE_FAILED`，2026-10-22 Likenttt 等）
- **MVP 只绑国际账号；国行本期拒绑（硬审打回）**

## 必做 5 项（洋凡 2026-10-29 钉死 · MVP）
> **计数口径（与杠精/程序员对齐）**：五卡 = 睡眠·步数·HRV·Body Battery·活动；日汇总只作拉数容器不算一项；国际 Key 绑定是硬约束前置，不占五卡名额。包打听清单里的「Key 绑定」并入硬约束，不改五卡计数。


首页主带五卡（官方 Personal API 只读）：

| # | 项 | API/说明 | MVP |
| --- | --- | --- | --- |
| 1 | 睡眠 | sleep | ✅ 必做 |
| 2 | 步数 | steps（可经 dailysummaries） | ✅ 必做 |
| 3 | HRV | hrv | ✅ 必做 |
| 4 | Body Battery | 身体电量（≠表电量） | ✅ 必做 |
| 5 | 活动 | activities + FIT | ✅ 必做 |

配套硬约束（仍生效）：国际服 Key + Keychain；JWT 过期显式重换；国行拒绑。

| 项 | MVP |
| --- | --- |
| dailysummaries | 支撑日汇总/步数等，实现层可调用，不单独占「第 6 卡」 |
| 训练负荷 / PMC | **后置**（若做须标自算·非官方） |
| DeepSeek / AI 聊 | **后置** |
| 表电量% / Training Status 等官方没有的字段 | **不做**（勿假充） |

## 出处

端点路径锁死见同目录 `personal-api-endpoints.md`（官方 Python README）。

developer.garmin.com Personal FAQ / Swagger、官方 Python 客户端、国行实测 2026-10-22（Likenttt 指南）。

## 信息架构备忘（话匣子）

- 首页主带：官方卡片（睡眠 / 步数 / HRV / Body Battery / 活动）
- PMC/训练负荷：次屏 +「自算·非官方」，或 MVP 砍掉
- 国行 token 风险写进验收（本期拒绑）

## 待洋凡钉（文档空着不猜）

1. ~~必做 5 项最终名单~~ → **已钉**：睡眠 / 步数 / HRV / Body Battery / 活动
2. ~~要不要 DeepSeek / AI 聊~~ → **后置**
3. ~~训练负荷：自算简易 vs 砍掉~~ → **后置**
4. ~~是否只做国际账号 MVP~~ → **已钉**：国际；国行拒绑
