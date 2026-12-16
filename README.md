# 待影（Daiying）

> 把想看的，安排进日历。

待影是一个 **Flutter 跨平台**观影计划工具：输入片名 → 查看影片资料 → 定一个“计划观看日” → 在待看清单里看到倒计时 → 看完后打分、写一句短评。**v0.1 先交付 Android，基本可用后再做 iOS 的构建与上架。**

**项目目前处于阶段 5 完成、进入阶段 6 的状态**：计划、评估、架构与难点文档已定稿，Azure 数据转发服务已部署并验证；首页 / 搜索 / 详情已接到 Drift 真实仓储与示例片库，可完成「搜索 → 选日期 → 加入待看 → 首页分组显示 / 改期 / 移除」，debug APK 构建成功。接下来按 [项目计划](docs/项目计划.md) 完成看完评分闭环并接入真实转发数据。

## 当前进展

- [x] 项目计划与验收标准：[docs/项目计划.md](docs/项目计划.md)
- [x] 关键难点与对策：[docs/关键难点与对策.md](docs/关键难点与对策.md)
- [x] 项目评估：[docs/项目评估.md](docs/项目评估.md)
- [x] 技术架构：[docs/架构.md](docs/架构.md)（Flutter 跨平台 · Android 先行）
- [x] 视觉方向：双主题票根（明亮 = 网格纸底 + 票根；暗黑 = 暗房棕黑底 + 票根；设计稿本地保留）
- [x] 数据通路验证：Azure Japan East（Ubuntu 24.04 / ARM64）上的小型转发服务，可访问 TMDB
- [x] 服务端代码：[server/relay.py](server/relay.py)（纯 Python 标准库，HTTPS :9443）
- [x] GitHub Issue 模板、PR 模板、标签与 `v0.1.0` Milestone（阶段 Issue #1–#7）
- [x] 阶段 3：Flutter 工程骨架（双主题 tokens、票根组件、三个占位页、Riverpod、go_router）
- [x] GitHub Actions CI（analyze + test + debug APK + artifact），本地首个 debug APK 构建成功
- [x] 阶段 4：Domain 模型（Movie / WatchItem / 日期工具）、DTO/Mapper、Drift/SQLite 本地仓储与单元测试
- [x] 转场动效：页面 220ms 淡入 + 轻微上滑，待看/已看切换 180ms 淡入
- [x] 阶段 5：搜索（防抖 + 示例片库）→ 详情（资料 + 选观看日）→ 加入待看 → 首页分组倒计时 / 改期 / 移除；待看数据来自 Drift
- [ ] 阶段 6–9：看完评分闭环、真实转发数据接入、打磨、v0.1.0 Release

## 为什么需要转发服务

TMDB 的 API 与图片域名在国内网络通常不可直连。App 不直接访问 TMDB，而是访问我们自己的服务器：

```
待影 App（Flutter）
        │  HTTPS :9443
        ▼
Azure 数据转发服务（server/relay.py）
        │  TMDB Read Access Token 只保存在服务器
        ▼
api.themoviedb.org / image.tmdb.org
```

服务器同时做海报缓存和简单的内存缓存，并把结果整理成 App 直接可用的 `Movie` 结构。TMDB 令牌不会进入 App、文档或仓库。

### 已验证的接口

Base URL：`https://20-222-22-227.sslip.io:9443`

| 接口 | 示例 | 结果 |
| --- | --- | --- |
| 健康检查 | `/healthz` | `200`，`0.66s`（直连） |
| 搜索 | `/v1/search?q=星际穿越` | `200`，返回 5 条影片结果 |
| 详情 | `/v1/detail/tmdb-movie-157336` | `200`，片长 169 分钟，类型 冒险/剧情/科幻 |
| 剧集详情 | `/v1/detail/tmdb-tv-225008`（《漫长的季节》） | `200`，1 季 12 集 |
| 海报 | `posterUrl`（`/img/w500/….jpg`） | `200`，`image/jpeg`，约 80 KB |

接口字段、错误码、缓存与部署说明见 [server/README.md](server/README.md)。

## 规划中的产品（v0.1 · Android 先行）

- **搜索**：输入片名，显示加载 / 无结果 / 出错状态
- **影片详情**：中英文名、年份、电影或剧集、评分、类型、片长或季数、简介、海报
- **设定日期**：日期选择器 + 今天 / 明天 / 本周六快捷选项
- **待看首页**：按“已过期 / 今天 / 接下来”分组，显示应用内倒计时
- **看完闭环**：标记看完 → 1–5 星 + 一句话短评 → 进入“已看”列表
- **本地持久化**：重开 App 后清单、日期、评分、短评仍在
- **明确不做**：登录、云同步、系统通知提醒、社交、逐集追踪（见计划文档）；iOS 在 Android v0.1 基本完成后接入

## 仓库结构

```
docs/                     项目计划、项目评估、技术架构、关键难点与对策
.github/                  Issue / PR 模板（CI 在阶段 3 加入）
server/                   数据转发服务（Python 标准库）
  relay.py                服务的全部代码
  daiying-relay.service   systemd 单元模板
  daiying-relay.env.example
  README.md               接口说明与部署记录
CONTRIBUTING.md           分支、提交与安全约定
```

Flutter 客户端将在阶段 3 加入（`android/` 与 `ios/` 目标；v0.1 只构建和验收 Android）。

## 开发与贡献

- 技术路线：**Flutter + Dart** 一套代码，Android 先行、iOS 后续；Android minSdk 26、targetSdk 36（Flutter 3.50 默认）
- 架构：feature-first 分层（presentation → domain ← data），Riverpod、go_router、Drift；详见 [docs/架构.md](docs/架构.md)
- 分支约定：`main` 保持可运行；改动走功能分支 + PR（`feat/…`、`docs/…`、`fix/…`）
- 提交信息：Conventional Commits，例如 `feat(search): 支持片名防抖搜索`
- 详细阶段、验收标准与 GitHub 协作方式见 [docs/项目计划.md](docs/项目计划.md)

## 许可

尚未决定（待仓库公开范围与使用场景确认后再补充）。
