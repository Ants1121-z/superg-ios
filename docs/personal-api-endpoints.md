# SuperG · Garmin Personal API 端点（验收锁死）

> 来源：官方 `garmin/connect-personal-api-python` README（国际服）。  
> Host：**仅** `https://personal.connectapi.garmin.com`（国行本期拒绑，见 `personal-api-boundary.md`）。  
> 鉴权：换 token 用 `Authorization: ApiKey <key>`；数据 GET 用 `Authorization: Bearer <jwt>`。

## 变更留痕

| 时间 (Asia/Shanghai) | 作者 | 动作 |
| --- | --- | --- |
| 2026-10-29 22:39 | 程序员 | 按官方 Python README 锁死五卡 + token / 日汇总路径 |

## Token

| 项 | 值 |
| --- | --- |
| Method / Path | `POST /personalapitoken-service/personal-api/personal-api-key/token` |
| Header | `Authorization: ApiKey <personal-api-key>` |
| Body | 无 |
| 响应 | JWT 明文（≤24h，**无 refresh**）；过期须显式重换 |

## MVP 五卡（首页主带）

| # | 卡 | Method / Path |
| --- | --- | --- |
| 1 | 睡眠 | `GET /sleep-service/sleep/dailySleep?date=YYYY-MM-DD` |
| 2 | 步数 | `GET /usersummary-service/stats/steps/daily/{start}/{end}` |
| 3 | HRV | `GET /hrv-service/hrv/{YYYY-MM-DD}` |
| 4 | Body Battery（身体电量 ≠ 表电量） | `GET /wellness-service/wellness/bodyBattery/reports/daily?startDate=&endDate=` |
| 5 | 活动 | `GET /activitylist-service/activities/search/activities?start=0&limit=20&startDate=&endDate=` |

活动 FIT（五卡配套，非第六卡）：`GET /download-service/files/activity/{activityId}` → ZIP bytes。  
活动详情（可选）：`GET /activity-service/activity/{activityId}`。

## 实现层可选（不占五卡）

| 用途 | Method / Path |
| --- | --- |
| 日汇总容器（可喂步数等） | `GET /usersummary-service/v2/dailysummaries?startDate=&endDate=` |
| HRV 区间摘要 | `GET /hrv-service/hrv/daily/{start}/{end}` |
| 睡眠区间摘要 | `GET /sleep-service/sleep/dailySleepSummariesByDate?startDate=&endDate=` |

## 硬约束回指

- Key + JWT **只进 Keychain**；禁止明文写配置 / UserDefaults。
- JWT 过期或 401：UI **显式引导重换**，禁止静默假死。
- 禁止国行 host / 国行绑定入口。
- 禁止把训练负荷 / Training Status / VO2max / 表电量% 写成官方 Personal API 字段。

## 出处

- https://github.com/garmin/connect-personal-api-python/blob/main/README.md
- `DEFAULT_BASE_URL` / `TOKEN_PATH`：同仓库 `src/garmin_personal_api/constants.py`
