# NexaOsmium for HarmonyOS NEXT

[English](README.md) | **简体中文** | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Español](README.es.md) | [Русский](README.ru.md) | [Português](README.pt.md)

**NexaOsmium** 是 Osmium 的第三方社区项目，致力于打造最好用的 HarmonyOS NEXT 平台 Osmium 客户端，使用 **ArkTS** 与 **ArkUI** 构建，连接 Osmium 官方账号与信令服务。软件本体由 **NexaCloud** 实际运营和维护，内核由 **Osmium Team** 维护，本项目参加 **SinoFlare NorthStar Initiative** 计划。

- 应用名称：**NexaOsmium**
- 客户端版本：**1.2.0**
- 内核版本：**1.3.1.0**
- 协议版本：**1.3.1.0**
- 官方 GitHub：[github.com/nexacloud-cn/nexaosmium](https://github.com/nexacloud-cn/nexaosmium)
- 官方网站：无
- 运营与维护：**NexaCloud**（软件本体）· **Osmium Team**（内核）
- 反馈与帮助：**support@nexacloud.cn** 或 [GitHub Issues](https://github.com/nexacloud-cn/nexaosmium/issues)
- 开源协议：**NexaOsmium 非商业许可证 1.0**（详见 [LICENSE](LICENSE)）
- 本项目参加 **SinoFlare NorthStar Initiative** 计划

## 功能特性

- **首次启动引导**：语言选择（HarmonyOS 风格圆圈单选、支持搜索，覆盖 10 种语言）→ 设备形态选择（手机、三折叠、电脑、折叠电脑、平板），选择结果持久化并可在设置中修改；启动时不再显示开屏动画或欢迎页。
- **按设备形态适配**：电脑与折叠电脑采用 Windows 风格布局（侧边栏 + 标题栏）；三折叠、平板与手机按窗口宽度与折叠状态自适应重排。
- **全新视觉**：墨纸单色编辑风（Ink & Paper）——暖炭黑 `#111110` / 暖纸白 `#F1EFE9` 双主题；界面不使用任何高饱和强调色，主操作采用「墨色反转」按钮（深色主题为象牙白底深字，浅色主题为近黑底纸白字），配细发丝描边与小圆角（按钮 10、标签 6、卡片 12），仅保留低饱和语义色用于状态点与错误提示；几何「N」标志与全套应用图标；所有图标均使用 `SymbolGlyph`（`sys.symbol.*`，经 `Icons.ets` 映射）。
- **真实账号流程**：登录、注册、邮箱验证码、找回密码、两步验证（2FA）、登录密钥登录、登录密钥管理、图形验证码挑战，全部对接 Osmium 官方真实接口。
- **第三方平台绑定与登录**：支持使用 Google / QQ / 微信账号登录，以及在「我的」中绑定或解除第三方平台账号；授权在系统浏览器中完成，应用通过轮询自动获取结果，绑定状态与可用平台均由服务端实时返回。
- **真实串流**：WSS 信令、UDP 传输、AES-256-GCM 加密媒体与原生视频解码；设备发现、配对、连接历史、快捷启动均使用官方真实数据。会话内提供控制中心（画质预设、音频转发、断开连接）与底部工具栏（点控、键盘、请求刷新关键帧、控制、断开）。
- **应用锁**：默认关闭，可在设置中开启。4 位数字密码仅保存在本机，不上传服务器；使用 PBKDF2-SHA256（10 万次迭代）与随机盐派生密钥，并内置失败次数限制、冷却锁定与旧版哈希自动升级。
- **手写笔压感检测**：在「设置 → 控制与输入 → 手写笔压感」中提供压感检测画板，基于 HarmonyOS 原生触摸事件实时显示输入源（手写笔 / 手指 / 鼠标 / 其他）、归一化压力与峰值、原始压感、倾斜角与坐标，笔画粗细随压力变化；实际压感取决于设备与兼容手写笔，Osmium 串流协议暂未定义压感字段。
- **二维码扫描**：HarmonyOS Scan Kit 相机预览与相册识别，支持手动输入设备码。
- **多语言**：简体中文、繁體中文、English、日本語、한국어、Français、Deutsch、Español、Русский、Português，切换后即时生效。

## 版本信息

| 组件 | 版本 |
| --- | --- |
| NexaOsmium | 1.2.0 |
| Osmium 内核 | 1.3.1.0 |
| 协议版本 | 1.3.1.0 |
| 开源协议 | NexaOsmium 非商业许可证 1.0 |

## 更新日志

### 1.2.0

1. 桌面端壳与页面重构：WinUI 结构布局 + HarmonyOS Design 视觉令牌，侧边导航、标题栏、设备详情列表、连接页双栏、字体/圆角/动效统一优化。
2. 移动端页面按 Harmony Design 重构：28vp 大标题、16vp 卡片圆角、悬浮毛玻璃底部导航、更大的触控区域与更平滑的页面过渡。
3. 界面模式支持根据窗口大小与比例自动适配，并在设置中新增“界面模式”（自动 / 移动端 / 桌面端）。
4. 删除本机应用锁功能（AppLock 服务、应用锁页面、PinPad）及其设置入口和路由。
5. 新增 Beta 功能“碰一碰共享屏幕”：基于 Share Kit harmonyShare 碰一碰发送屏幕共享邀请，接收设备打开邀请链接后通过正常会话流程连接；已标注 Beta 且暂未考虑并入主线更新。
6. 版本信息更新：客户端 1.2.0、内核 1.3.1.0、协议版本 1.3.1.0、构建日期 2027-01-01；设置与关于页新增 1.2.0 更新说明和元旦祝福。
7. 项目仓库迁移至 `github.com/nexacloud-cn/nexaosmium`，应用内 GitHub、Issue 与反馈链接同步更新。
8. 修复桌面/移动预览与连接表单中的显示布局问题，补齐缺失图标定义并优化抗锯齿。

### 1.1.0

1. 品牌升级为 NexaOsmium，启用全新 Logo、应用名称、开屏与登录页。
2. 重构全部页面 UI，统一浅色 / 深色主题设计语言。
3. 新增首次启动引导：全球语言选择 → 设备形态选择。
4. 按设备形态适配界面，电脑形态采用 Windows 风格侧边栏与标题栏布局。
5. 优化应用锁界面并提升安全性（PBKDF2-SHA256、失败次数限制与冷却锁定）。
6. 移植 GitHub Android 版注册、找回密码、2FA 与登录密钥流程（真实接口）。
7. 新增第三方平台账号绑定与第三方登录（Google / QQ / 微信，真实 OAuth 流程）。
8. HarmonyOS Design 风格组件：系统控件、细分割线、扁平全宽底部标签栏，统一浅色 / 深色主题与各二级页面。
9. 更新项目信息与多语言文案。
10. 修复底部导航栏遮挡：为系统手势区预留安全高度，四个标签页内容底部留白，导航栏始终可见且不遮挡内容。
11. 纯黑 / 纯白单色视觉：深色纯黑 `#000000`、浅色纯白 `#FFFFFF` 画布，中性灰阶卡片与发丝分割线，单一钴蓝强调色只用于按钮、开关与链接；移除全部装饰性渐变、光晕、模糊球与彩色投影，底部导航改为扁平全宽标签栏。
12. 注册页在服务端关闭注册时显示清晰说明，并提供 Google 账号登录入口（服务端当前仅开放 Google OAuth，邮箱注册接口返回关闭）。
13. 标签页支持左右滑动切换，底部导航固定并实时联动选中状态；内容区自动避开系统手势区。
14. 新增「手写笔压感」检测页（设置 → 控制与输入）：通过 ArkUI 触摸事件识别手写笔输入源，实时显示压力百分比、峰值压力、原始压感（0–65535）、倾斜 X/Y 与坐标，并按压力动态调整画板笔画粗细；手指输入可正常书写并提示未检测到手写笔。受限于 Osmium 串流协议无压感字段，当前压感仅在本机检测与展示。
15. 视觉与交互重设计：移除启动开屏动画与首次引导欢迎页；启用暖炭黑 / 暖纸白与余烬橙的新设计系统，重绘几何「N」标志与全套应用图标；重构设备操作面板（「连接到设备」主操作 + 分组次级操作）、侧边栏与顶栏；重做串流会话 HUD、控制中心面板、底部工具栏、键盘输入条及连接 / 错误 / 断开界面，并将会话底栏中无实际截屏实现的「截图」入口替换为真实可用的「刷新」（向主机重新请求关键帧），同时移除会话控制面板中没有协议实现的麦克风 / 剪贴板占位开关；设置页开关强调色统一为余烬橙；同步移除各页面遗留的冷蓝色硬编码。
16. 第三次视觉重设计「墨纸 Ink & Paper」：全面移除余烬橙等高饱和强调色与渐变，界面转为单色编辑排版风格；主操作统一为平直的墨色反转按钮（左对齐文字 + 尾部箭头，深色主题象牙白底、浅色主题近黑底），卡片与弹层收紧为 10–12 圆角并加细发丝描边；开关、滑块、分段控件、单选、步骤条、底部导航激活态全部改为中性墨色；错误 / 成功提示改为中性描边条 + 低饱和语义图标；设置页、我的、关于、登录、注册、找回密码、两步验证、登录密钥、应用锁、二维码扫描、被控、手写笔压感与消息中心同步完成单色化；「关于」与帮助入口的 GitHub 链接更新为 `github.com/nexacloud-cn/nexaosmium`。
17. 许可证与文档更新：开源协议由 MIT 切换为 **NexaOsmium 非商业许可证 1.0**（允许非商业使用、修改与分发并保留声明；未经 NexaCloud 书面授权，禁止通过应用商店、应用市场、包管理器、软件共享站等渠道发布或分发，经版权人 NexaCloud 单独书面许可除外；附加限制与其他条款冲突时以附加限制为准）。新增以英文为默认、覆盖 10 种语言的多语言 README，并同步更新应用内关于页与多语言许可说明。
18. 项目信息更新：官方仓库更新为 github.com/nexacloud-cn/nexaosmium；明确 NexaOsmium 为 Osmium 第三方社区项目，致力于打造最好用的 HarmonyOS NEXT 平台 Osmium 客户端，软件本体由 NexaCloud 实际运营和维护，内核由 Osmium Team 维护，本项目参加 SinoFlare NorthStar Initiative 计划；移除官方网站入口，新增「帮助与反馈」弹窗（发送邮件至 support@nexacloud.cn 或在 GitHub 提交 Issue）；README 新增爱发电支持链接（应用内不显示）；许可证附加限制扩展至 APK、HAP、IPA、APPX/MSIX 等任何安装包及应用商店、应用市场、软件共享站等渠道，并明确未经 NexaCloud 授权禁止上架应用商店。

## 构建环境

- HarmonyOS NEXT SDK 6.0.2 (API 22) 或更高版本
- HarmonyOS 命令行构建工具（hvigor）
- Node.js 18+

## 构建

```bash
hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon
```

未签名包输出到：

```text
entry/build/default/outputs/default/entry-default-unsigned.hap
```

在安装到设备之前，请使用自己的 HarmonyOS 签名证书与 Profile 签名。

## 项目结构

```text
AppScope/                     应用级配置与图标资源
entry/src/main/ets/
  common/                     主题、图标映射、多语言、响应式布局
  components/                 通用 UI 组件与首次启动引导
  models/                     账号、设备、会话与 API 数据模型
  pages/                      页面（首页、会话、设置、关于、语言、应用锁等）
  services/                   Osmium API、设备身份、会话控制与被控服务
  services/proto/             协议实现（Wire、Crypto、UDP、信令）
  views/                      主标签页视图
entry/src/main/resources/     图标与静态资源
docs/                         协议与被控说明
```

## 安全与隐私

- 仓库中不包含任何账号凭据、访问令牌、设备密钥、主机名或设备码。
- 登录状态与配对密钥均在运行时生成，仅保存在应用沙箱（HarmonyOS Preferences）。
- 应用锁密码仅以加盐派生哈希保存在本机，不会上传到服务器。
- 客户端仅连接 Osmium 官方接口，不包含遥测或第三方统计。

## 开发与运营

- **NexaCloud** — 软件本体运营与维护 — [github.com/nexacloud-cn/nexaosmium](https://github.com/nexacloud-cn/nexaosmium)
- **Osmium Team** — 内核维护
- 本项目参加 **SinoFlare NorthStar Initiative** 计划

## 反馈与帮助

- 邮箱：[support@nexacloud.cn](mailto:support@nexacloud.cn)
- GitHub Issues：[github.com/nexacloud-cn/nexaosmium/issues](https://github.com/nexacloud-cn/nexaosmium/issues)
- 支持项目：[爱发电 — ifdian.net/a/singapore](https://ifdian.net/a/singapore)（仅列于 README，应用内不显示）

## 开源协议

本项目采用 **NexaOsmium 非商业许可证 1.0**，完整英文许可证见 [LICENSE](LICENSE)。

- 允许非商业使用、修改与分发，需保留版权声明与许可声明。
- **附加限制——应用商店、应用市场、软件包与软件共享站分发**：尽管本许可证有任何其他规定，你不得以任何形式（包括但不限于 APK、HAP、IPA、APPX/MSIX 或任何其他安装包），通过任何应用商店、应用市场、包管理器、软件共享站、下载站、仓库或类似分发渠道，发布、分发或提供本软件或其任何衍生作品。此禁止包括但不限于：
  - 华为应用市场（Huawei AppGallery）
  - Google Play Store
  - Apple App Store
  - F-Droid
  - Amazon Appstore
  - 任何第三方 APK、HAP、IPA 或其他软件包托管站点、软件共享站、下载站、仓库或市场（包括免费与付费软件共享站）
- 无论分发是否免费或是否具有商业目的，本禁止均适用。通过此类渠道分发需获得版权人 NexaCloud 的单独书面授权。就本附加限制而言，版权人为 NexaCloud。未经 NexaCloud 授权，本项目禁止上架任何应用商店。
- 优先声明：本附加限制与许可证其他条款冲突时，以本附加限制为准。

> In the event of any conflict between this Additional Restriction and any other provision of this license, this Additional Restriction controls.

## 免责声明

NexaOsmium 是面向 Osmium 生态的社区客户端，请仅用于访问你拥有或已获明确授权的设备与账号。
