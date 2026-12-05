# 免费备用代理

[![最新版本 v1.2.0](https://img.shields.io/badge/%E6%9C%80%E6%96%B0%E7%89%88%E6%9C%AC-v1.2.0-3b82f6)](https://github.com/KarlDuncan/FreeProxyBackup/releases/tag/v1.2.0)
[![开源协议](https://img.shields.io/github/license/KarlDuncan/FreeProxyBackup?label=%E5%8D%8F%E8%AE%AE)](LICENSE)

基于开源项目 [FlClash](https://github.com/chen08209/FlClash)（Clash.Meta / Mihomo 内核，GPL-3.0）定制的跨平台代理客户端，支持 **Windows** 与 **Android** 双端。

---

## 一、快速下载

> 最新版本：**[免费备用代理 v1.2.0（点击跳转下载页）](https://github.com/KarlDuncan/FreeProxyBackup/releases/tag/v1.2.0)**

| 平台 | 官方下载（GitHub） | 国内高速直链（免代理） |
|---|---|---|
| **Android 手机**（arm64） | [APK 官方直链](https://github.com/KarlDuncan/FreeProxyBackup/releases/download/v1.2.0/FreeProxyBackup-v1.2.0-android-arm64.apk) | [国内线路 1](https://ghfast.top/https://github.com/KarlDuncan/FreeProxyBackup/releases/download/v1.2.0/FreeProxyBackup-v1.2.0-android-arm64.apk) ｜ [国内线路 2](https://gh-proxy.com/https://github.com/KarlDuncan/FreeProxyBackup/releases/download/v1.2.0/FreeProxyBackup-v1.2.0-android-arm64.apk) |
| **Windows 电脑**（绿色版） | [ZIP 官方直链](https://github.com/KarlDuncan/FreeProxyBackup/releases/download/v1.2.0/FreeProxyBackup-v1.2.0-windows-x64.zip) | [国内线路 1](https://ghfast.top/https://github.com/KarlDuncan/FreeProxyBackup/releases/download/v1.2.0/FreeProxyBackup-v1.2.0-windows-x64.zip) ｜ [国内线路 2](https://gh-proxy.com/https://github.com/KarlDuncan/FreeProxyBackup/releases/download/v1.2.0/FreeProxyBackup-v1.2.0-windows-x64.zip) |

---

## 二、界面与功能说明（Windows / Android 通用）

软件采用左右分栏（电脑）或底部导航栏（手机）布局，核心只有 **5 个页面**：

### 1. 仪表盘（首页）
- **右下角圆形开关按钮**：一键启动 / 停止代理核心。
  - **手机端**首次点击会弹出系统「网络连接 / VPN 授权请求」，点「确定」即可。
  - **电脑端**会自动接管系统代理（若同时装有 Clash Verge 等其他代理软件，请勿两边同时开启系统代理或 TUN 模式）。
- **出站模式切换**：
  - **规则（Rule，推荐默认）**：国内网站直连、国外被墙流量走代理，速度快且不影响国内 App。
  - **全局（Global）**：所有流量全部走代理。
  - **直连（Direct）**：全部不走代理。
- **流量与状态卡片**：实时显示上传/下载速度、已用流量、当前内核运行时长。

### 2. 代理（节点选择与测速）
- 点击顶部或页面内的 **测速图标（闪电/延迟按钮）**，对当前订阅分组下的节点批量测延迟。
- 绿色数字（如 `180 ms`）表示节点可用，直接点击任意低延迟节点即可秒切；超时/红色节点不要选。

### 3. 配置（订阅管理 & 一键搜免费机场）
- **顶部雷达图标按钮（自动搜 GitHub 免费机场并导入）**：Windows 与 Android 双端均可用。点击后自动扫描内置 10 个日更免费开源源 + 在线检索 GitHub 近 3 天更新的活跃 Clash 仓库，通过国内镜像校验通过后自动批量导入/更新。
- **内置「免费备用」订阅**：软件首次启动时自动导入，后续打开若距上次更新超 1 小时自动静默刷新。
- **自定义订阅**：点右下角/右上角 `+` 号可随时导入自己的机场链接或本地 `.yaml` 文件。

### 4. 请求 / 日志（排障查看）
- 如果某个网页打不开，可以在「请求」里查看该域名走了哪个节点或直连，在「日志」里查看订阅拉取或节点连接报错。

### 5. 工具 / 设置
- **系统代理 / TUN 模式（电脑）**：日常浏览网页开「系统代理」即可；需要让命令行或不支持系统代理的软件也走代理时，再开启 TUN 模式。
- **开机自启 / 静默启动（电脑）**：按需在「应用设置」中开启。
- **外观与语言**：支持跟随系统深色/浅色主题、自定义主题色。

> **安全提醒**：内置及自动搜索的节点均来源于互联网公开开源订阅池，仅适合临时查资料与应急备用。走公共免费节点时请保持「规则模式」，**切勿登录网银、支付或重要隐私账号**。

---

## 三、内置 10 个每日更新免费订阅来源与致谢

本项目内置与自动导入功能引用的 GitHub 活跃开源仓库（点击直接跳转）：

1. [ermaozi/get_subscribe](https://github.com/ermaozi/get_subscribe)
2. [peasoft/NoMoreWalls](https://github.com/peasoft/NoMoreWalls)
3. [Barabama/FreeNodes](https://github.com/Barabama/FreeNodes)
4. [snakem982/proxypool](https://github.com/snakem982/proxypool)
5. [Au1rxx/free-vpn-subscriptions](https://github.com/Au1rxx/free-vpn-subscriptions)
6. [mfuu/FreeProxies](https://github.com/mfuu/FreeProxies)
7. [sunmiao4458/free-proxy-airport](https://github.com/sunmiao4458/free-proxy-airport)
8. [kooker/FreeSubsCheck](https://github.com/kooker/FreeSubsCheck)
9. [zhuhaiuk/free-nodes](https://github.com/zhuhaiuk/free-nodes)
10. [xyfqzy/free-nodes](https://github.com/xyfqzy/free-nodes)

客户端与内核致谢：
- 基于 [chen08209/FlClash](https://github.com/chen08209/FlClash) 二次定制，内核基于 [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo)。
- 本项目严格遵循原项目的 **[GPL-3.0 License](LICENSE)** 开源协议，完整保留原作者版权与许可条款。
- 界面内装饰立绘/头像素材（Velina Airgid、艾莲·乔）版权归米哈游《绝区零》所有，仅作个人学习交流使用。
