# 参与待影

待影是一个个人主导的独立 Flutter 跨平台产品（Android 先行，iOS 后续），流程按正常开源项目来：每个阶段都在 GitHub 上留痕，方便回看决策和迭代。

## 工作流

1. 从 `main` 开分支：`feat/<short-name>`、`fix/<short-name>`、`docs/<short-name>`、`chore/<short-name>`。
2. 小步提交，提交信息使用 Conventional Commits：
   - `feat(search): 支持片名防抖搜索`
   - `fix(home): 修正过期天数计算`
   - `docs: 完成项目评估`
3. 推送分支并开 Pull Request，关联对应 Issue（`Closes #12`）。
4. 至少本地验证通过后再合并到 `main`。squash merge 或 rebase 均可。

## 分支约定

- `main`：始终可构建、可运行。
- 不直接向 `main` 推未经验证的提交（实验性改动放功能分支）。

## Issue

- 每个阶段在 Milestone `v0.1.0` 下有一个 Issue；bug / 功能建议用仓库模板。
- 标签含义：`type:*` 类型，`area:*` 涉及模块，`priority:*` 优先级。
- 提交 PR 时写 `Closes #编号`，合并后 Issue 会自动关闭。

## 安全与隐私

- **不要提交**：`.tooling/`、`tmdb-api-key.txt`、`local.properties`、`design/`、`handoff/`、`*.keystore`、任何 TMDB 或 Azure 令牌/密码。
- TMDB 令牌只保存在 Azure 服务器的 `/etc/daiying-relay.env` 中；服务端不记录搜索词和令牌。
- 推送前看一眼 `git status`，确认没有把本机运行产物或凭据带进来。

## 提交前检查

```bash
git status --short
git diff --check
```

Flutter 工程加入后，还应在提交前运行：

```bash
flutter analyze
flutter test
flutter build apk --debug
```

## 许可

仓库尚未声明开源许可；在所有者确定之前，默认保留所有权利。
