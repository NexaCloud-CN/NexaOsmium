# NexaOsmium 1.2.0 发行说明

- 应用名称：NexaOsmium for HarmonyOS NEXT
- 客户端版本：1.2.0
- 内核版本：1.3.1.0
- 协议版本：1.3.1.0
- 构建日期：2027-01-01
- 官方仓库：https://github.com/nexacloud-cn/nexaosmium
- 反馈与帮助：support@nexacloud.cn 或 https://github.com/nexacloud-cn/nexaosmium/issues
- 许可证：NexaOsmium Noncommercial License 1.0

## 发行包类型

本次提供 **源码 + 未签名 HAP 发行包**：

- `NexaOsmium-1.2.0-source.zip`
- 解压后包含 `NexaOsmium-1.2.0-unsigned.hap`
- 另在 `release/` 目录单独提供 `NexaOsmium-1.2.0-unsigned.hap`

HAP 已使用 HarmonyOS Command Line Tools 6.1.1（HarmonyOS 6.1.1 Beta1，API 24）中的 hvigor 6.24.1 编译成功；工程 target/compatible SDK 仍为 6.0.2（API 22）。由于工程未配置 signingConfigs，产物为 **未签名 HAP**，安装到真机前请使用自己的 HarmonyOS 签名证书和 profile 签名。

## 发行包内容

```text
AppScope/                       应用级配置与图标资源
entry/                          应用模块（ArkTS 源码、C++ 源码、资源、原生库）
docs/                           协议与被控端文档
hvigor/                         构建配置
preview/                        桌面端 / 移动端静态 UI 预览页
README*.md                      多语言项目说明
build-profile.json5             构建配置
code-linter.json5               代码检查配置
hvigorfile.ts                   根构建脚本
oh-package.json5                工程包信息（version 1.2.0）
LICENSE                         许可证
RELEASE_NOTES_1.2.0.md          中文发行说明
RELEASE_NOTES_1.2.0_EN.md       English release notes
```

说明：源码包不包含 `signing/` 目录、`.git`、构建缓存及已签名 HAP；`signing/` 中的证书与 profile 仅保留在原始工程中，请自行妥善保管。

## 本次编译信息

- 编译工具：`D:\tools\hmos-cli\command-line-tools\bin\hvigorw.bat`
- 编译命令：`hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon`
- 编译结果：`BUILD SUCCESSFUL`
- 产物：`entry/build/default/outputs/default/entry-default-unsigned.hap`（约 4.0 MB）
- 编译期间修复：`SessionPage.ets` 中删除应用锁后残留的 `C.radius` 引用（该文件只导入了 `SessionC`）

## 重新构建方法

环境要求：

- HarmonyOS NEXT SDK 6.0.2（API 22）或更高
- HarmonyOS 命令行构建工具（hvigor）
- Node.js 18+

在工程根目录执行：

```bash
hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon
```

未签名输出路径：

```text
entry/build/default/outputs/default/entry-default-unsigned.hap
```

安装到真机前需要使用自己的 HarmonyOS 签名证书和 profile 对 HAP 签名。

## 1.2.0 更新说明

1. 桌面端壳与页面重构：采用 WinUI 结构布局 + HarmonyOS Design 视觉令牌，包括侧边导航、标题栏、设备详情列表、连接页双栏布局，统一字体、圆角、颜色与动效。
2. 移动端页面按 Harmony Design 重构：28vp 大标题、16vp 卡片圆角、悬浮毛玻璃底部导航、更大的触控区域与更平滑的页面过渡。
3. 界面模式支持根据窗口大小和比例自动适配移动端/桌面端，并在“设置 → 设备 → 界面模式”中提供 自动 / 移动端 / 桌面端 切换。
4. 删除本机应用锁功能：移除 AppLock 服务、应用锁页面、PinPad 组件、设置入口和路由。
5. 新增 Beta 功能“碰一碰共享屏幕”：
   - 入口：设置 → 实验性功能 → 碰一碰共享屏幕
   - 明确提示：Beta 功能，暂未考虑并入主线更新
   - 实现：基于 Share Kit `harmonyShare.on('knockShare')`，发送端启用被控模式并通过 `systemShare.SharedData` 发送包含设备码与临时访问码的邀请链接；接收端通过 `nexaosmium://connect` 深链打开并连接会话
   - 使用条件：两台鸿蒙设备亮屏解锁并开启华为分享；发送端首次被连接时需授权屏幕采集；接收端需由 NexaOsmium 打开邀请链接
6. 版本信息更新为客户端 1.2.0、内核 1.3.1.0、协议 1.3.1.0、构建日期 2027-01-01；设置页与关于页保留版本信息、更新说明，并加入“祝大家元旦快乐”。
7. 项目仓库迁移至 `github.com/nexacloud-cn/nexaosmium`，应用内 GitHub、问题反馈链接与全部多语言 README 已同步更新。
8. 修复桌面端/移动端 UI 预览与连接页表单的显示布局问题，补齐缺失图标定义，优化抗锯齿与动效。

## 已知限制

- 本包提供的 HAP 为未签名版本，需要自行签名后安装；如重新构建，输出路径与文件名同上。
- “碰一碰共享屏幕”为 Beta 功能，依赖设备支持 `SystemCapability.Collaboration.HarmonyShare`。若接收端系统将自定义链接交给浏览器而不是 NexaOsmium，需要后续配置 App Linking 域名以保证一步直达。
- 被控端屏幕采集需要系统授权；模拟器上屏幕采集回调可能不生效，请以真机验证为准。
- 许可证为 NexaOsmium Noncommercial License 1.0：允许非商业使用、修改与分发并保留声明；未经 NexaCloud 书面授权，禁止通过应用商店、应用市场、软件分享站等渠道分发安装包。

## 元旦祝福

祝大家元旦快乐！
