# 更新日志（Changelog）

本项目遵循 [语义化版本规范](https://semver.org/lang/zh-CN/)。

## [v1.0.0] - 2026-12-05

### 新增
- 基于 FlClash（Clash.Meta / Mihomo 内核）定制发布 **Windows** 与 **Android** 双端版本。
- 内置「免费备用」订阅（`ProfilesAction.ensureFreeProfile`），支持 6 条国内可直连开源镜像自动容错切换。
- 应用启动时自动检测并导入/刷新免费备用订阅，失败时保留上次可用配置。
- 安卓应用名称与 Windows 窗口标题统一为 **「免费备用代理」**。
- 补全中文界面使用说明、版本管理规范与一键发版脚本 `scripts/publish-release.ps1`。
