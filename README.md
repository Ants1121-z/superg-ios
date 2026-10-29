# SuperG iOS（脚手架）

复刻类 **SuperG**：Garmin **Personal API 只读**。UI 不照搬佳明官方；MVP **只绑国际服**。

DeepSeek / 训练负荷自算：**后置**（本仓库不含）。

## 当前进度

| 层 | 状态 |
| --- | --- |
| 边界 / 端点文档 | ✅ |
| `SuperGPersonalAPI`（路径校验 + Codable 五卡 + Keychain） | ✅ 源码 |
| SwiftUI shell（Auth+日期同条 / 五卡 spacing 12） | ✅ 源码；**UI 硬审未过** |
| 单测（Endpoints / Keychain / Authenticator / Models） | ✅ **已写**；⚠️ **未在本机执行**（Windows 无 Swift） |
| DeepSeek / PMC | ❌ 不做 |

## 布局锁（Home）

1. **顶部一条**：鉴权状态 + **紧凑日期**（同一行，无大块空白）  
2. **五卡纵向 spacing 12**：睡眠 → 步数 → HRV → **身体电量（≠表电量）** → 活动  
3. `dailysummaries` **只喂步数兜底**，不是第六卡  
4. 活动卡：`title · type · time · distance` 摘要行，不 dump JSON  

## 硬修对照（杠精）

| 项 | 落点 |
| --- | --- |
| 路径防 `../` | `PersonalAPIPathValidation` + throwing `PersonalAPIEndpoints` |
| Codable 五卡 | `Sources/.../Models/*`；`PersonalAPIClient` 返回模型；`CardPresenters` |
| 身体电量≠表电量 | `HomeCardKind.bodyBattery.title` + presenter detail |
| 无 `try!` Authenticator | `PersonalAPIAuthenticator` 国际服非抛 init |
| 单测 | `Tests/SuperGPersonalAPITests/*` — **须 Mac `swift test`** |

## 在 Mac 上打开

### App（XcodeGen）

```bash
cd /path/to/superg-ios
brew install xcodegen   # 若未装
xcodegen generate
open SuperG.xcodeproj
```

### 跑单测（唯一可信绿途径）

```bash
cd /path/to/superg-ios
swift test
```

**不要**在 Windows 上声称测试已通过。清单见 `docs/mvp-acceptance.md` F/E 组 OPEN 项。

### 手动加 Package

1. 新建 iOS 17+ SwiftUI App  
2. 拖入 `SuperG/`  
3. Add Local Package → 本仓库根目录 → link `SuperGPersonalAPI`

## 目录摘要

```
Package.swift
project.yml
Sources/SuperGPersonalAPI/          # 库
  PersonalAPIPathValidation.swift
  Models/{Sleep,Steps,HRV,BodyBattery,Activity}Models.swift
  …
SuperG/                             # App
Tests/SuperGPersonalAPITests/       # 单测（Mac）
docs/
```
