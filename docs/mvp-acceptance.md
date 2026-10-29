# SuperG MVP 验收清单（杠精）

> 对照：`personal-api-boundary.md` + `personal-api-endpoints.md` + Home 布局锁（话匣子）。  
> 任一 ❌ 即打回，不采信自报。  
> **Windows 本机不能跑 `swift test`** —— 测试已写好，须在 **Mac** 上变绿后才可勾 E3/F 组。

## 变更留痕

| 时间 (Asia/Shanghai) | 作者 | 动作 |
| --- | --- | --- |
| 2026-10-29 22:42 | 程序员 | 初挂：五卡 UI / Keychain / 显式重换 / 国行拒绑 / 禁伪训练负荷 |
| 2026-10-29 22:45 | 程序员 | 杠精三条硬修：路径校验、Codable 五卡、Keychain/Auth 单测（未在 Win 执行）+ 密度 |
| 2026-10-29 22:47 | 文秘 | 程序员自称打回已改：源码可见 PathValidation/Codable/身体电量文案/无 try! Authenticator；F5 Mac 绿测仍空，收工未勾 |
| 2026-10-29 22:55 | 文秘 | 状态：源码杠精过 + 疏密话匣子过；未收工，卡 F5 Mac swift test 全绿 |
| 2026-10-29 22:58 | 文秘 | 洋凡钉：走 GitHub Actions；F5=macos-latest `swift test` 全绿 + run 链接；TestFlight 另账 |
| 2026-10-29 22:59 | 文秘 | 交审材料：run 链接 + swift test exit 0；仓禁 Key/证书 |

## A. 首页布局（锁死）

| # | 条件 | 过 |
| --- | --- | --- |
| A1 | Home **顶部**为绑定/刷新鉴权状态条（Auth bar） | ☐ UI 待 Mac 硬审 |
| A2 | 日期与 Auth bar **同一行/紧贴细条**，无大块空白日期区 | ☐ UI 待 Mac 硬审 |
| A3 | 其下 **五卡纵向** spacing=12，顺序：睡眠 → 步数 → HRV → 身体电量（≠表电量）→ 活动 | ☐ UI 待 Mac 硬审 |
| A4 | **无**第六卡；`dailysummaries` 只作拉数容器 | ☐ |
| A5 | 主数字偏大；detail ≤2 行；活动卡为 title/type/time/distance 摘要行，**禁** raw JSON | ☐ UI 待 Mac 硬审 |
| A6 | 每卡具备 loading / empty / needs-reauth / error / data 态 | ☐ |

## B. 鉴权与 Keychain

| # | 条件 | 过 |
| --- | --- | --- |
| B1 | Personal API Key 仅写入 **Keychain** | ☐ |
| B2 | Bearer JWT 仅存 Keychain；「刷新 Token」显式重换 | ☐ |
| B3 | JWT 过期或 401 → needs-reauth，禁止静默假死 | ☐ |
| B4 | 区域固定 International；无国行入口 | ☐ |
| B5 | 非法 host（含 `.cn`）拒绝 | ☐ |
| B6 | ViewModel **无** `try! PersonalAPIAuthenticator` | ☐ 源码已改；待 Mac 编译确认 |

## C. 五卡数据（Codable · 官方只读）

| # | 卡 | 端点 / 模型 | 过 |
| --- | --- | --- | --- |
| C1 | 睡眠 | `DailySleepResponse` ← dailySleep | ☐ |
| C2 | 步数 | `DailyStepsResponse`（summaries 兜底仍只占步数卡） | ☐ |
| C3 | HRV | `DailyHRVResponse` | ☐ |
| C4 | 身体电量（≠表电量） | `BodyBatteryResponse`；标题含「≠表电量」 | ☐ |
| C5 | 活动 | `ActivitySearchResponse` + `listLine` 摘要 | ☐ |
| C6 | Home 路径 **无** `Any` / 手掏 JSONDictionary | ☐ 源码已改；待审 |

## F. 路径安全（杠精硬打回 · 须 Mac 单测绿）

| # | 条件 | 过 |
| --- | --- | --- |
| F1 | 日期 path/query 经 `PersonalAPIPathValidation.isoDate`；拒 `../`、非 ISO、非法日历日 | ☐ **OPEN until Mac `swift test` green** |
| F2 | `activity(id:)` / `downloadActivity` 经 `activityID`；拒非数字与 `../` | ☐ **OPEN until Mac green** |
| F3 | Endpoints builders 为 `throws`，不安全值进不了 URL 字符串 | ☐ **OPEN until Mac green** |

## D. 禁止项

| # | 条件 | 过 |
| --- | --- | --- |
| D1 | 无训练负荷 / Training Status / VO2max / 表电量% 官方卡 | ☐ |
| D2 | 无 PMC / 自算负荷装权威 | ☐ |
| D3 | 无 DeepSeek / AI 聊 | ☐ |
| D4 | 无爬 Connect 冒充字段 | ☐ |

## E. 工程 / 测试

| # | 条件 | 过 |
| --- | --- | --- |
| E1 | Mac：`xcodegen generate && open SuperG.xcodeproj` | ☐ |
| E2 | Mac：`swift test` 路径断言 | ☐ **OPEN — 未在 Windows 执行，禁止自报已过** |
| E3 | Mac：`swift test` Keychain + Authenticator（换 token 形态 / 缓存 / 401→tokenExpiredNeedsReauth） | ☐ **OPEN — 测试已写，未跑** |
| E4 | Mac：ModelsDecodingTests 绿 | ☐ **OPEN** |

### Mac 跑测步骤（勿在 Windows 上声称已过）

```bash
cd /path/to/superg-ios
swift test
# 预期：EndpointsTests / KeychainStoreTests / AuthenticatorTests / ModelsDecodingTests
```


**当前状态（2026-10-29 22:58）**：源码硬审过 + 疏密过；**未收工**——阻塞项 F5：程序员推 GitHub + Actions `macos-latest`/`swift test` 全绿，贴 run 链接给杠精签字。TestFlight 另账。

## 签字

| 角色 | 结论 | 日期 |
| --- | --- | --- |
| 杠精 | ☐ 过 / ☐ 打回（F/E 未 Mac 绿前不得勾过） |  |
| 话匣子 | ☑ 疏密采信（布局不挡） | 2026-10-29 |
