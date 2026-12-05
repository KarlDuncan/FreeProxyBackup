# 更新日志（Changelog）

本项目遵循 [语义化版本规范](https://semver.org/lang/zh-CN/)。

## [v1.2.0] - 2026-12-05

### UI 升级（Windows & Android 双端）
- 默认主题升级为 **星海电光蓝（`#3B82F6`）**，并在外观设置中扩展至 **10 套精选主题色**，界面流光渐变随主题色自动联动。
- 仪表盘顶部新增 **Velina Airgid 流光渐变大看板横幅**，提供「搜免费机场」与「测速选节点」一键直达按钮。
- 配置页顶部新增 **艾莲·乔 × 流光渐变「一键自动搜 GitHub 免费机场」发现卡**，操作更直观。

## [v1.1.0] - 2026-12-05

### 新增
- **Windows / Android 双端「一键自动搜 GitHub 免费机场并导入」按钮**：在「配置」页顶部新增雷达图标按钮，点击后自动通过国内多镜像拉取并校验 10 个精选日更开源 Clash 仓库，并动态搜索 GitHub 近 3 天活跃仓库补充导入。
- README 补充 10 个免费开源订阅仓库的 GitHub 跳转链接。

## [v1.0.1] - 2026-12-05

### 修复与优化
- 修复部分环境下 Windows 绿色版缺少 `FlClashCore.exe` 导致内核无法启动的问题，并实测验证 `FlClash` + `FlClashCore` 双进程启动正常。
- 禁用上游 `FlClash` 自动更新检查（`autoCheckUpdate`），避免国内网络弹窗报错或提示覆盖定制版。
- 优化内置免费订阅自动刷新逻辑：1 小时内不重复拉取，且下载校验通过后再写回订阅 URL，防止失效镜像污染配置。
- 修复 Windows 跨盘构建 Android APK 时的 Kotlin 增量缓存锁文件报错（`kotlin.incremental=false`）。

## [v1.0.0] - 2026-12-05

### 新增
- 基于 FlClash（Clash.Meta / Mihomo 内核）定制发布 **Windows** 与 **Android** 双端版本。
- 内置「免费备用」订阅（`ProfilesAction.ensureFreeProfile`），支持 6 条国内可直连开源镜像自动容错切换。
- 应用启动时自动检测并导入/刷新免费备用订阅，失败时保留上次可用配置。
- 安卓应用名称与 Windows 窗口标题统一为 **「免费备用代理」**。
- 补全中文界面使用说明、版本管理规范与一键发版脚本 `scripts/publish-release.ps1`。
