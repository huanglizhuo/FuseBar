# 开发预览验收记录

## 2026-12-31：1.7.0 (17) 能耗面板与取消沙盒

环境：macOS 26.7 (25G229)，Apple M5 Pro。以下“探针”是编译了生产源码的独立临时程序，不是安装后的 FuseBar。

- 测试：`zsh Scripts/test.sh` 通过 118 项 XCTest 和 34 项 Swift Testing，含能耗模型、建议规则、设置迁移，以及侧边菜单关闭后停止采样。最后一项最初失败：`SideSubmenu` 关闭后仍持有内容，采样继续；现在关闭时释放内容。
- 读取范围（探针）：无沙盒时可读 937/937 个本用户进程；使用原沙盒权限时只能读到自身。
- 数值核对：单核满载约 2.4–6.5 W；GPU 满载 4 秒时进程能耗仅 0.016 W，因此面板注明不含 GPU。整机功耗单位为毫瓦（电压 × 电流与 `SystemPowerIn` 一致），约每分钟更新。
- 面板开销（探针，约 1200 个进程，36 秒）：0.62 秒 CPU，约为单核的 1.7%，含界面绘制。
- 退出（探针，对象为自建 App 和进程）：正常退出成功；拒绝退出的 App 保持运行，强制退出后结束；结束进程成功；启动时间不符的 pid 不会被结束。
- 设置迁移（探针）：相同 Bundle ID、Developer ID 签名的无沙盒程序能读取旧容器设置，旧安全书签可解析。
- 界面：中英文、浅色和深色由离屏渲染生成，均已目视检查，含展开进程的状态。
- 实机升级（本机 1.6.2 → 发布前的开发构建，版本号当时仍为 1.6.3，Developer ID 签名，未公证，两架构）：签名符合旧版的 designated requirement。首次启动后旧设置迁移完成，“保持唤醒”自动恢复；定位状态仍为 AuthorizedAlways，bluetoothd 日志显示蓝牙会话正常建立，无新崩溃报告。
- 例外：`recentAudioOutputs` 未迁移，因为早先的测试数据仍在 cfprefsd 缓存中，迁移不覆盖已有的键。仅影响运行过这些测试的机器；已从备份补回。注意 `defaults read com.clothpath.fusebar` 在容器存在时读的是旧容器，核对时应读 `~/Library/Preferences` 中的文件。
- 发布：从 GitHub 公开地址重新下载 ZIP，SHA-256 与 `SHA256SUMS.txt` 一致，Gatekeeper 判定为 Notarized Developer ID，公证票据有效，含 x86_64 与 arm64，权限仅定位一项。
- 尚未验证：面板中的 Wi-Fi 名称、蓝牙设备列表和能耗数值；真实菜单中的点击与悬停；Intel、桌面 Mac 和较早的 macOS。

## 2026-10-19：1.4.1 (10) 权限说明与 self-hosted 发布准备

- 系统定位用途文案和 Wi-Fi 面板解释已更新为中、英、日、法、西五种语言：显示当前 Wi-Fi 名称、打开面板时列出附近网络；授权可选，不读取地理位置、不上传网络名称。仅文案变化，未改权限/扫描逻辑。
- `xcodegen generate` 完成；`zsh Scripts/build.sh` 成功；`zsh Scripts/test.sh` 通过 83 项 XCTest 和 26 项 Swift Testing。10 个 strings 文件通过 plutil；未将这些检查记为权限弹窗或硬件实测。
- GitHub 专用 runner `fusebar-mac-arm64` 已在当前 Mac 注册为 LaunchAgent，标签 `fusebar-release`，GitHub API 确认 online。安装包来自 actions/runner v2.337.0，SHA-256 与 GitHub 下载清单匹配。
- 新增仅仓库 owner 从 main 手动触发的构建/发布 workflow；App Store 目的地检查用匹配 ID、错误 Bundle ID、缺失 App 三种 fixture 自检通过。GitHub 路径显式 dispatch 原公证验证 workflow，避免 GITHUB_TOKEN 推 tag 不触发 push workflow。
- 新 Bundle ID `com.clothpath.fusebar` 已注册（CQB2YC925X，Team N9Q47Y2LQ4）；新商店记录及上传尚待完成。旧商店条目保留，不修改其 bundle ID。

## 2026-10-19：App Store 实时审核状态核查

- asc 0.18.6 查询确认 App 6812443369 的 1.0 (1) 为 `REJECTED`，审核提交 `d8d7295d-4b20-49d4-acce-7ec60e472361` 为 `UNRESOLVED_ISSUES`；旧记录“尚未提交”不再适用。
- 已登录 Brave 的审核详情显示唯一问题为 2.4.5(i)：解释 `com.apple.security.personal-information.location` 的用途及功能入口。Apple 明确只补充解释无需新 binary；未要求新增截图、视频或账号材料。
- CLI readiness 检查的构建、文案、定价和联系人项通过；3 张桌面截图为 COMPLETE。此结果不代表拒绝已解除或功能通过审核。
- 商店 Bundle ID 为 `com.clothpath.mergebar`；当前项目为 1.4.0 (9)、`com.clothpath.fusebar`。新版尚未上传到此商店条目，不能直接混用两个标识。
- 核对 1.0 历史源码中的 Wi-Fi 名称按钮、定位授权与 CoreWLAN SSID 读取，保存未发送的 [英文回复草稿](../Distribution/APP_REVIEW_RESPONSE_1.0.md)。本次未改代码、未构建或做真机权限回归，也未修改远端资料、回复 Apple 或重新提交审核。

日期：2026-09-15。环境：Apple Silicon、macOS 26、Xcode 26.6，最低构建目标 macOS 14。

## 已验证

| 项目 | 结果 |
| --- | --- |
| XcodeGen 工程生成 | 成功，生成工程已保留，无包下载依赖 |
| Debug 原生应用构建/本地签名 | 成功，产物 `build/Build/Products/Debug/FuseBar.app` |
| LSUIElement | Info.plist 实际值为 true |
| XCTest | 11 项通过，0 失败 |
| 系统适配器只读烟雾测试 | 电池/CoreWLAN/CoreAudio 连续读取 5 次，未请求蓝牙授权、未写音量；检查值域与未知状态，不代表外设兼容性验证 |
| 圆环浅色/深色导出 | 10 个状态均已渲染并目视检查，含实际 22 pt 画布和放大视图 |
| 三页面排版 | 使用应用实际 SwiftUI 页面和模拟状态，经 AppKit 离屏渲染检查 |
| 偏好恢复 | 独立 UserDefaults suite，重建 Store 后开关状态保留 |
| 源码索引 | 已建立 codebase-memory-mcp 图谱 |

测试内容：9%/10%/19%/20% 阈值，接电抑制低电警报，无电池/未知区别，电量夹取，SSID 隐藏不等于断开，RSSI 分档，禁用指标退出优先级，零音量静音，全关仍保留入口摘要，充电角标，设置恢复和系统读取。

## 环境问题与处理

- 初次 XCTest 被沙箱禁止连接 testmanagerd；在允许本机测试服务的环境中重跑通过。
- 初次图谱进程无法在受限沙箱访问图形会话；允许图形会话后导出成功。
- SwiftUI ImageRenderer 不能绘制 AppKit 原生滑块/复选框；三页面预览改用离屏 NSHostingView，圆环仍使用 ImageRenderer。
- Computer Use 两次连接 FuseBar 超时。没有据此宣称菜单栏点击、焦点、Escape 或权限弹窗已通过 UI 验收。
- CoreAudio 烟雾测试有系统 HAL 诊断消息，返回值域测试通过；需要在硬件回归中观察，不把它当成所有输出设备均可控的证据。

## 尚待发布前验收

- [ ] 实际菜单栏图标及 tooltip、单击打开、点击外部/Escape 关闭、设置页切换。
- [ ] 首次使用、蓝牙允许/拒绝/撤回、定位允许/拒绝/撤回的完整 UI 流程。
- [ ] 接拔电源、实际低电阈值、Wi-Fi 开关/断网/切换网络。
- [ ] AirPods 等已配对设备连接/断开；未枚举 BLE 设备的文案可理解性。
- [ ] 音量写入、静音、切换默认输出、HDMI/USB/聚合/多声道设备。
- [ ] 登录启动的系统批准流程、注销再登录验证；当前测试不更改用户登录项。
- [ ] Mac mini/无电池、Intel、macOS 14/15/26、刘海与多显示器。
- [ ] VoiceOver、键盘、增强对比度、睡眠恢复和 8 小时能耗/内存采样。
- [x] 原生分层应用图标、兼容 ICNS 与外观预览。
- [x] Developer ID 签名、公证与分发包：自 1.0.1 起经 `Scripts/release.sh` 与 GitHub Action 校验发布（v1.0.1、v1.2.0、v1.2.1）。

结论：可构建、可运行的开发预览；尚未达到正式发行验收标准。约 3 秒轮询已实现，事件级更新与长期能耗优化是下一阶段。

## 2026-09-15 · SF Symbols 图标修订

- 手绘充电折线改为官方 `bolt.fill`；Wi-Fi 改用支持 variableValue 的官方符号。其余角标及连接点统一为 SF Symbols，连续电量环保留自定义绘制。
- 弹窗电池、Wi-Fi 和声音图标按状态选择；蓝牙行使用通用无线天线符号并保留中文标签。
- 核对本机 Apple CoreGlyphs 名称及版本元数据：所有新增引用兼容 macOS 14。没有进行 macOS 14 真机验证。
- 构建成功；既有 11 项 XCTest 全部通过，0 失败。
- 已导出并目视检查浅/深色 12 个圆环状态（新增中等和较弱信号），以及三页面模拟预览。确认 variableValue 分层绘制生效，充电符号完整，页面无缺失符号。
- 本次未进行实际菜单栏点击、硬件切换或能耗测试；上方尚待验收列表仍有效。

## 2026-09-15 · 底部单一状态提示

- 取消蓝牙常驻点和右侧角标；底部提示固定在 x=11 的中轴，扩大底部缺口至 80°。正常时留空，警告/充电/静音只显示一项，均使用官方 SF Symbols。
- 图标与标题共享同一优先级决策：严重低电 → Wi-Fi 断开 → 低电 → 充电 → 静音。蓝牙在详情与可选悬停摘要中显示，沿用已保存的蓝牙偏好。
- XCTest 14 项通过，0 失败。新增覆盖逐步解除多个异常后下一提示显现、蓝牙不占位、禁用指标及未展示状态仍保留详情。
- 已检查浅/深色 12 状态图谱与三页面模拟预览：没有右侧角标、底部符号居中、正常状态无蓝牙点，静音符号不碰撞圆环。构建及图谱导出成功。
- 本次仍是模拟 UI 验证，不替代菜单栏实机交互与硬件切换验收。

## 2026-09-15 · 原生 Liquid Glass 应用图标

- 制作 `AppIcon.icon`：系统背景 + 三组原创 SVG 前景，启用原生 glass。图层保持未裁切的 1024 × 1024 画布，不含烘焙光影、位图纹理或 SF Symbols 导出图像。
- 本机 Icon Composer 1.6 的官方 ictool 成功渲染 Default、Dark、ClearLight、ClearDark、TintedLight、TintedDark 六种外观，均已目视检查；另导出 16/32/64/128/256 px 默认外观，检查 32/64 px 辨识度。
- Xcode 26.6 成功执行 CompileAssetCatalogVariant，应用包包含 `Assets.car` 和 `AppIcon.icns`。Info.plist 的 CFBundleIconName 与 CFBundleIconFile 实际值均为 AppIcon。
- 已导出独立 `Design/AppIcon/FuseBar.icns`，与本次编译产物一致。
- XCTest 14 项通过，0 失败。未修改菜单栏 template 状态图形和系统状态读取代码。
- 尚未在旧版 macOS 真机检查回退效果，也未完成多背景下系统动态照明的实机验收；工具渲染和资源编译成功不代表 Apple 审核认证。

## FuseBar 1.0 — 2026-09-16

- Renamed product, scheme, source/test folders and executable to FuseBar. Bundle ID is `com.clothpath.fusebar` with Team `N9Q47Y2LQ4` in project.yml.
- Release Archive succeeded with arm64 and x86_64 slices. Verified signed entitlements: App Sandbox, Bluetooth and optional location access. Added PrivacyInfo.xcprivacy for app-only UserDefaults use.
- 14 XCTest cases passed, 0 failures (`/private/tmp/fusebar-tests.log`). This is not full interactive permission or multi-device verification.
- App Store Connect upload of version 1.0 build 1 succeeded (`/private/tmp/fusebar-upload.log`).
- Store screenshot artwork uses the production PopoverView rendered by NSHostingView, with a live read-only local snapshot from a separate renderer. No SSID or Bluetooth device names appear. Output is 2880×1800. These are composed product images, not desktop screen captures or proof of sandboxed hardware behavior.
- Native computer-use app selection timed out for the menu-bar-only app. Do not treat this as a verified installation failure or as successful interactive testing.
- Developer ID Application certificate created in Xcode with user authorization; private key remains in Keychain. No credentials are committed.

### Distribution verification

- Developer ID export and stapling completed. `codesign --verify --deep --strict`, `stapler validate`, and Gatekeeper assessment all passed locally (`source=Notarized Developer ID`).
- App Store Connect: three screenshots uploaded by the owner; version 1.0 (1), metadata, free pricing and published privacy declaration completed. Add for Review succeeded; UI explicitly shows **Ready for Review** and **added for review**. This is not yet **Waiting for Review** or App Store approval.
- GitHub release pipeline uses local Xcode signing/notarization and hosted macOS verification. No Apple secrets are stored in Actions. First hosted run passed signature, Team ID, bundle/version, stapled ticket and Gatekeeper checks; its lipo command order was corrected before rerunning.
- Hosted verification rerun succeeded: https://github.com/huanglizhuo/FuseBar/actions/runs/35002736988 . It published https://github.com/huanglizhuo/FuseBar/releases/tag/v1.0 with FuseBar-1.0-macOS.zip and SHA256SUMS.txt. Release is no longer a draft. ZIP SHA-256: `12897085eaa987cd90a920a2574ee08d05be8f6cf5613a17753ebad3f3f70adc`.

## 2026-09-16 — FuseBar promotional video

- Created the editable HyperFrames project at `videos/fusebar-launch`, three linked 10-second scenes with original icon fusion, a real native UI screenshot, and GitHub download CTA.
- Final strict HyperFrames check reported no lint/runtime/layout/contrast findings; inspected scene snapshots and decoded final MP4 frames.
- MP4 verified: 30 seconds, 1080×1080, 60 fps, H.264/AAC, 3,944,460 bytes. Original synthesized soundtrack, no external music samples.
- These are marketing visuals, not additional live hardware verification.
- X copy prepared for @huang4fun. Upload blocked (`Not allowed` and native picker error); not published. Details and continuation steps in `videos/fusebar-launch/REVIEW.md`.


## 2026-09-16 — Volume dots and Personal Hotspot

- `zsh Scripts/build.sh`: successful native Debug build. Final `zsh Scripts/test.sh`: 17 tests passed, 0 failures, including volume boundaries, priority suppression, CoreWLAN-missing/hotspot fallback, ordinary Wi-Fi and associated networks without an available path.
- Read-only local probe observed CoreWLAN unavailable inside the tool sandbox while a Wi-Fi-only Network path was satisfied/expensive. Outside that sandbox CoreWLAN reported station mode, RSSI -31, with the same satisfied/expensive Wi-Fi path. No SSID, BSSID or IP was recorded.
- A tool compiled from production SwiftUI/StatusStore/SystemReader rendered the current local state with the chain-link icon and connected hotspot/metered detail. This exposed and verified a startup race fix: path changes arriving during the first hardware sample are resampled immediately. This is live local data in an offscreen production view, not an on-screen capture of a newly installed distribution build.
- Light/dark fixture galleries regenerated at 66 pt and actual 18 pt. Four dots stay symmetric, separate from arc endpoints; priority glyphs replace them; Personal Hotspot symbol is visible in both sizes. These are simulated fixture previews, not live hardware verification.
- `personalhotspot` represents expensive Wi-Fi paths (including iPhone Personal Hotspot), using public Network.framework. The signal does not prove manufacturer; ordinary metered Wi-Fi may also use the link glyph. No private API, SSID heuristics, scan or new entitlement.
- Full physical hotspot disconnect/reconnect, VPN combinations, macOS14/15 and Intel remain unverified. Existing GitHub1.0/App Store build1 have not been replaced by this change.

- Video v2: HyperFrames0.8.41 strict check passed with zero findings;17 stills and encoded contact sheet inspected. Export34.000s,1080square60fps,H.264/AAC,4,580,955bytes;2040frames fully decoded. Opening uses a menu-bar concept and continuous zoom/curl/four-dot fusion; labels demonstrate volume and hotspot. End card marks new features as a preview. See `videos/fusebar-launch/REVIEW.md`.

## 2026-09-16 — 1.0.1 distribution preparation

Release archive 1.0.1 (2) succeeded. Developer ID export and Apple notarization succeeded; stapler validation and Gatekeeper assessment passed (`source=Notarized Developer ID`). Executable contains x86_64 and arm64. ZIP prepared for hosted verification. App Store export failed at productbuild with userCanceledErr (-128), before upload; installer-key signing authorization needs to be completed locally. Computer-use calls currently time out, so App Store Connect and X cannot be changed through that connection.

GitHub 1.0.1 published successfully: https://github.com/huanglizhuo/FuseBar/releases/tag/v1.0.1 . Verification Action35063495541 completed successfully, checking Apple Team, Developer ID, bundle/version, arm64+x86_64, stapled ticket and Gatekeeper. Source/tag commit af059f2. ZIP SHA256 f64d313f7ea7312235910b2f2490e0ee4ddd5ef4ac6639c97b5e97fd9ecb9513. Video v2 is attached as a release asset.

## System shortcut buttons

Added Applications launcher and Mission Control buttons to the status panel. Verified this Mac has /System/Applications/Apps.app (com.apple.apps.launcher) and Mission Control.app (com.apple.exposelauncher); older Launchpad paths are supported as fallbacks. Opening uses NSWorkspace after closing the popover; missing app/open errors are visible, and an async failure reopens the panel. No new entitlement or runtime dependency.

`Scripts/build.sh` succeeded; existing 17 XCTest cases passed. Offscreen production-view render inspected and saved as docs/previews/quick-actions.png: both controls fit at the bottom without clipping. Computer-use getApp timed out, so actual button-triggered Apps/Mission Control presentation and older-macOS fallback remain unverified. These changes are in the local development build, not the published 1.0.1 ZIP.

## 2026-09-16：控制中心第一批（未发布）

- 需求范围和分期已写入 `docs/CONTROL_CENTER_PLAN.md`；保留现有圆环和热点逻辑。新增声音输出页、应用页（搜索、运行标记、固定/取消固定、独立持久化），复用系统启动器/Mission Control 入口。
- Xcode 开发签名构建通过；21 项测试全部通过，新增 4 项覆盖应用去重、搜索、缺失应用保留与固定列表持久化。受限 shell 首次无法访问开发签名，使用现有签名身份在允许的本机环境重跑成功；没有创建新证书。
- 独立原生离屏程序只读枚举：5 个可用声音输出、1 个当前输出、8 个普通运行应用。`docs/previews/control-center.png` 为真实数据的离屏 NSHostingView 渲染，不是实机弹窗点击或沙箱权限验证。
- Computer Use 列举桌面成功，但打开开发版 FuseBar 超时；应用激活、Apps/Launchpad、Mission Control、沙箱内输出切换/设备拔插仍待实机验证。本次没有改变当前输出、网络或蓝牙，没有退出用户应用。
- Wi-Fi 选择、蓝牙连接、文件夹、废纸篓、逐窗口操作仍在后续阶段，未以可用功能宣传或发布。

## 2026-09-16：系统能力审查与第二批开发补全

- 官方功能对照：`SYSTEM_CAPABILITY_RESEARCH.md`；代码审查：`CAPABILITY_REVIEW.md`；逐项进展：`CONTROL_CENTER_PLAN.md`。未宣称完整替代系统 Dock/控制中心。
- 最终开发签名构建通过；25 项测试全部通过（2026-09-16 21:42），覆盖扫描结果去重/当前 AP 保留、同名不同认证网络、固定顺序边界、无效书签保留及移除。Swift 编译无代码警告；仅 Xcode 常见的未使用 AppIntents 元数据提示。
- `docs/previews/system-controls.png` 为原生离屏渲染，已检查 Wi-Fi 权限/未扫描、蓝牙未授权、文件夹空状态、系统目录滚动布局。只读枚举当时为 4 个声音输出、1 个当前输出、8 个运行应用；与先前 5 个输出的差异说明硬件列表会变化，不代表自动拔插验收。
- Computer Use 访问 FuseBar 超时；访问 Finder 也出现远超设定超时的阻塞。未完成真实点击验收，停止依赖该路径。本次没有执行网络扫描/加入/关机、音频静音/切换、蓝牙连接、用户文件选择或其他应用隐藏等实机写操作。
- 新增只读用户选择文件、app-scope bookmarks 权限；隐私政策和 Wi-Fi 定位用途文案同步更新。真实授权选择器、书签跨重启/文件移动、Wi-Fi 连接/断电、音频硬件写入和跨 macOS 版本仍待验证，不能用单元测试代替。
- 安装到 `/Applications/FuseBar.app`，签名严格校验通过。安装前版本备份为 `/private/tmp/FuseBar-before-controls.mfHdg6/FuseBar.app`；保留用户偏好。此为本地开发版本，未更新 GitHub Release 或 App Store 构建。

## 2026-09-16：热点图标尺寸与偏灰修正

- 菜单栏热点符号 8 → 6.5 pt（缩小 18.75%），圆环与符号中心位置不变。
- 同一热点快照、22 pt、2× ImageRenderer 对比：原 `.primary` 模板峰值 alpha = 0.870588；专用黑色单色模板峰值 alpha = 1.0。确认先前模板烘焙了额外透明度；最终颜色仍由系统 template 着色。弱轨道和未填充音量点继续按设计降低透明度。
- `Scripts/build.sh` 通过；原生离屏栅格对比通过。未新增仅重复尺寸常量的测试；未声称已对照实时系统菜单栏截图。安装应用严格签名验证通过，并重启开发版。

## 2026-09-16：首页应用网格与音量即时更新

- 构建成功，28 项测试通过：新增 6/12/13 个应用的网格边界、溢出占位、停止应用过滤与重复进程去重；CoreAudio 真实只读监听注册、重复 start 不增加注册数、stop 清空注册测试通过。
- `docs/previews/compact-home.png` 使用本机 8 个运行应用的原生离屏渲染，已检查两行网格、统一小按钮、音量百分比。超出两行分支通过模型测试；未声称已人工点击超出按钮。
- 音量 setter 与系统回读分离，滑块拖动/键盘输入都会写入；40 ms 合并为设计节流间隔，并非实测端到端延迟保证。声音独立事件监听与读回，不再依赖三秒轮询；保留轮询降级。没有为了测试改变用户真实音量或音频输出。
- 已更新本机 `/Applications/FuseBar.app` 并重启，签名严格校验通过。尚未更新公开发行版本。

## 2026-09-16：AirDrop 空图标与网络名称授权提示

- 本机 NSImage(systemSymbolName:) 证实 `airdrop` 不存在，导致空白；改为已验证的 `square.and.arrow.up`（分享语义，不宣称官方 AirDrop 专属标志）。系统功能目录全部 12 个 SF Symbol 名称解析成功。
- 原首页仅以连接且 SSID 为 nil 显示授权按钮，未区分授权和名称可用性。抽取实际 UI 使用的决策函数，29 项测试中授权但 SSID nil 用例先失败，再加入授权状态判断后全部通过。CLLocationManager 启动时创建但不请求权限、不订阅位置，独立发布权限状态；授权回调和刷新同步更新。已授权页面显示授权完成，SSID 不可读时如实提示暂不可用；未承诺这次修复可绕过 macOS 的 SSID 读取限制。
- 构建和严格签名验证通过；更新并重启本机开发版本。没有撤销/重置用户权限进行测试，没有读取或记录网络名称。

## 2026-09-16：返回位置与重新打开回首页

- 二级页面统一左上返回入口，移除底部返回。关闭后重新打开在 AppDelegate 的实际 show 路径重建 NSHostingController，避免 SwiftUI @State 保留旧页面；保留 StatusStore、持久化设置和授权。
- 构建通过、git diff --check 通过；原生离屏渲染检查 Wi-Fi、蓝牙、文件夹、系统四页左上返回位置（`docs/previews/system-controls.png`）。本次为低影响导航/UI 调整，未新增镜像实现的单元测试；未冒称实机点击验证。
- 安装并重启本机开发版，严格签名验证通过。

## 2026-09-16：菜单栏重复点击开关

- 修正 transient 自动关闭与默认 mouse-up toggle 的竞争窗口：NSPopover 改为 applicationDefined，按钮只在 leftMouseDown 切换。显式处理外部鼠标点击、应用失活与本地 Escape；鼠标位于状态按钮时外部/本地关闭监听不抢先关闭。监听仅在展示期间存在，关闭和退出时移除；不申请键盘全局监控或辅助功能权限。
- 临时原生测试程序从生产 AppDelegate 生成，仅暴露 popover 读数并使用 demo Store；调用实际 toggle selector 6 次，isShown 依次 true/false/true/false/true/false；performClose 后再次 toggle 为 true。此为原生生命周期集成检查，不是物理鼠标事件回放，原始点击时序未录制。
- 现有 29 项测试与最终构建通过，git diff --check 通过。修复 Swift 并发警告，事件监听内仅返回 Bool，不跨隔离返回 NSEvent。
- 安装并启动本机开发版、严格签名校验通过，保留关闭后重新打开首页的行为。
- 依据：Apple NSPopover.Behavior 的 transient 自动关闭与 applicationDefined 自主管理；Apple Monitoring Events 对本地/全局鼠标监听及移除的说明。

## 1.1.0 localization / GitHub release validation (2026-09-16)

- Five bundled `Localizable.strings` catalogs, each with 218 keys, plus localized Bluetooth/location permission descriptions. UI, runtime status/error strings and accessibility use the same resolver. Regional variants and ordered system preferences are supported; unsupported lists fall back to English, Chinese variants use Simplified Chinese.
- `zsh Scripts/build.sh` succeeded; `zsh Scripts/test.sh` passed 32 tests, including regional matching, preference order, unsupported-language fallback, bundled catalog parity and placeholder preservation. Format arguments containing `%` remain data.
- `zsh Scripts/render-readme-previews.sh` rendered six production native views in each of five languages. Reviewed English status/settings/guide/system, all five status pages, French long-form text and Spanish Wi-Fi layout. Corrected truncated home shortcuts using native mini buttons and intrinsic label sizing. These offscreen renders use a sample status and local app shelf; they are not live hardware or mouse-event verification.
- README now uses English 1.1.0 native previews. App Store submission/build/forms were not modified. Intel/older macOS runtime and live network switching remain unverified as recorded above.

- Universal Release archive succeeded (`arm64 x86_64`). Developer ID export was attempted three times: Apple timestamp service unavailable twice; Xcode account request failed once with NSURLError -1009 on an expensive/constrained hotspot path. Plain HTTPS connectivity to Apple succeeded. No 1.1.0 release asset has been published or claimed notarized. Awaiting authorization to temporarily disable Low Data Mode, then retry signing/notarization and restore the setting.

## Vibe Coding workspace (2026-09-17, development build)

- Implemented configurable Carbon global hotkey registration with exclusive conflict detection, enabled system-shortcut checks, persisted key code/modifiers, transactional replacement, clear/release and restart registration. Recorder uses local focused AppKit events; no Accessibility/Input Monitoring permission added. Escape cancels recording; recorded function/arrow keys have readable labels. Empty search Return does not launch an invisible result.
- Added optional coding layout, pinned+running home shelf, app picker with read-only scoped bookmarks, bounded common-directory app discovery, search with arrow/Return handlers, shared home context actions and frontmost-app indication. Fixed favorites remain present when stopped. Existing running items retain relative order; removal still compacts the running section and is not a claim that every running slot is immovable.
- Added local project name/folder/preview/repository editing and selection. Only HTTP(S) web entries without embedded credentials; folder access requires explicit selection and read-only bookmark. Remove changes local configuration only. No shell execution, server startup, window restoration or automatic Dock preference changes.
- 40 tests passed: existing status/localization coverage plus merged shelf overflow/stability, project validation/persistence/removal, shortcut encoding/validation, native recorder capture/cancellation, real Carbon registration conflict/release/re-registration, and an application-target Carbon hotkey event invoking the callback once while ignoring an unknown ID. The last test is event dispatch, not a physical keyboard event.
- Native offscreen production views rendered in five languages. Inspected coding home in English/Japanese, shortcut settings in English/French, project editor in English/Spanish; guide/settings use bounded scroll regions. `docs/previews/coding/` uses sample status/project and a local app list, not live hardware verification.
- Development build installed in /Applications/FuseBar.app with a backup under /private/tmp/FuseBar-before-coding.*; strict signature verification passed. Computer Use could not read this menu-bar app (timeout); physical hotkey delivery, full-screen/multiple-display behavior, keyboard selection/focus restoration, actual folder picker/bookmark reopening and complete Dock-free workflow remain manual acceptance items. No claim of complete runtime verification.
- App Store and public GitHub release were not changed. The existing release signing/network blocker remains separate from this development work.

### 2026-09-17 — 横向应用栏与文件选择器修复

- 首页两种布局均改为搜索框上方的单行水平滚动应用栏，无 12 项截断；13 个固定应用的顺序/完整性测试通过。System 首页快捷按钮移除，设置保留系统功能入口。
- 回归测试经真实 `FileShortcuts.add` 调用路径，注入返回取消的 NSOpenPanel 替身，在 runModal 期间发送 AppKit 失活通知，监测 NSPopover.performClose 请求。修复前出现 3 个断言失败；修复后保持弹窗，取消后正常关闭。该测试验证真实通知/关闭监听，不代表实机鼠标点击系统文件选择器的端到端验证。
- 原因：失活监听直接关闭弹窗，全局点击监听也没有系统选择器生命周期保护。三个选择器统一采用显式 presentation scope，关闭监听及快捷键/状态按钮均尊重该状态。
- `zsh Scripts/test.sh`：41 项测试、0 失败（/private/tmp/fusebar-panel-green.log）。`zsh Scripts/build.sh`：BUILD SUCCEEDED。
- 原生离屏视图渲染完成五语页面；检查英文编码首页与中文状态首页，单行应用位于搜索上方且无 System 快捷按钮。示例状态属于预览，非实时硬件证据。

### 2026-09-17 — 恢复两行应用栏

- 按用户调整恢复六列、最多两行，位置仍在搜索框上方。超过 12 项时前 11 项加省略号进入完整应用页，保留固定/运行筛选。System 快捷按钮移除和文件选择器修复未改动。
- `zsh Scripts/build.sh` 成功；五语原生离屏预览生成完成，检查英文编码首页确认六列换行且搜索框位于应用栏下方。此轮为布局调整，未新增测试或重复运行全套测试。
- 开发构建通过严格签名检查并替换 `/Applications/FuseBar.app`，已重新启动。

### 2026-09-17 — 标题栏快捷按钮与菜单栏加粗

- 构建成功（/private/tmp/fusebar-header-build.log），`git diff --check` 通过。此次布局/绘制参数调整未新增测试。
- 五语原生离屏预览生成，检查英文编码页确认标题右侧四个无文字图标、底部无重复快捷入口、两行应用栏保留。悬停名称使用 SwiftUI help，尚未进行实机鼠标悬停验收。
- 菜单栏渲染显式启用 emphasized：外环 1.7 pt、默认中心符号 bold；22 pt 画布与位置不变，详情图标保留原笔画。
- 开发构建及安装后的应用严格签名验证通过，已替换并启动本机 /Applications/FuseBar.app。

### 2026-09-17 — 设置回到底部、移除读取/刷新行

- Settings 从顶部移至左下角，保留 ⌘,；移除状态页读取说明与刷新按钮，保留自动刷新。
- `zsh Scripts/build.sh` 成功；五语离屏预览生成完成，检查英文状态首页确认顶部三个图标、左下设置、声音滑块后直接为页脚。纯布局修改未新增/重跑单元测试。
- 构建与安装后严格签名检查通过，已替换并启动本机 FuseBar。

### 2026-09-17 — 输入源图标、切换与显示模式

- 独立 Apple Development 签名 `.app` 验证程序使用与 FuseBar 相同沙箱权限。本机 ABC、Hiragana、微信输入法均读取并解码原生图标成功。`TISSelectInputSource` 实际切换返回 0、读回匹配，恢复原输入源返回 0、读回匹配。证据：`/private/tmp/fusebar-input-sandbox-verification.log`。未修改系统已启用的输入源集合。
- 通知与显示逻辑：仅输入源 ID 变化触发两秒展示，重复刷新不延长，连续变化延长到最新一次；常驻设置持久化。失败读回不伪装成功。单元测试覆盖时间边界、未知值、语言回退、设置恢复和拒绝切换。
- 实际图标预览发现 Canvas 中 NSImage 模板中心空白；改为 CoreGraphics 单色透明度掩码及 CGImage 绘制，保留白色镂空。新增回归测试确认白色镂空透明、Orb 中心确实有图案；原生三输入源预览已目视检查。
- 最新完整测试日志 `/private/tmp/fusebar-input-final-tests.log`；46 项测试全部通过。五语界面预览包含样例系统状态与本机真实输入源名称/图标，不标记为实时菜单栏截图。
- 电脑控制 `getApp('/Applications/FuseBar.app')` 返回 timeoutReached，尚未完成原生鼠标选择、输入中候选框、跨应用焦点恢复的端到端验收。实际沙箱切换成功不等同于上述交互场景均已验证。
- 不读取按键、正文或候选内容；输入法内部 Shift 中英文模式未承诺检测。ABC 使用公开但已弃用的 IconRef 图像转换作为兼容路径，不调用私有 API。
- 最终 `zsh Scripts/build.sh` 成功，构建及安装后严格签名检查通过；已备份旧应用、替换 `/Applications/FuseBar.app` 并确认新进程启动。未 push、未发布 GitHub 或 App Store。

### 2026-09-17 — 输入源 light/dark 主题修复

- 可重复渲染测试复现：InputSourceGlyph 在 dark 环境中心像素仍为黑色（redComponent=0，预期 >0.8）。原因是弹窗与菜单项直接使用第三方原始黑色图片，未采用模板着色。圆环输出的最终 isTemplate 标记仍存在。
- 弹窗图标改用 CGImage 模板与语义 primary；原生输入源菜单项使用 templateIcon，交由菜单适配外观及高亮。
- `zsh Scripts/test.sh`：47 项、0 失败，含明暗图标与 Orb 中心颜色回归；`zsh Scripts/build.sh` 成功，git diff --check 通过。
- 目视检查本机 ABC、Hiragana、微信输入法的明暗原生离屏图谱：暗底亮图、亮底暗图，镂空保留。未改变用户系统主题；这些是渲染验证，不是实际 NSStatusBar 壁纸/高亮的端到端截图。

### 2026-09-17 — 缩小输入法图标

- 圆环中心图案由 9 pt 缩至 7 pt；输入源行、原生菜单图片逻辑尺寸与 SwiftUI frame 统一限制为 14 pt。保持单色模板与中心位置。
- 构建、严格签名检查及 git diff --check 通过。重新生成五语预览及明暗图谱，目视检查深色图谱确认更小的图案与间距。此次纯尺寸调整未新增/重跑单元测试。
- 已替换并启动本机 FuseBar；原生菜单鼠标展开未作端到端验证。

### 2026-09-17 — 固定与运行应用按最近使用排序

- 首页合并列表按最近激活/启动置顶，固定应用仍保留，去重后维持两行/溢出规则；无记录运行应用按 launchDate 补齐。监听由弹窗生命周期移至 AppDelegate 启动/退出，FuseBar 自身和非 regular 应用不记入。
- 仅本机保存最多 100 个 bundle ID，普通 refresh 不改写记录。新增测试覆盖固定/运行混合排序、重复/失效 ID、重新激活置顶、持久恢复、忽略自身、刷新稳定与记录上限。
- `zsh Scripts/test.sh`：49 项、0 失败（/private/tmp/fusebar-recency-tests.log）；构建、严格签名检查及 git diff --check 通过。已替换本机应用并确认新进程运行。
- 未模拟用户跨应用鼠标切换；上述事件监听生命周期经代码审查，排序与保存经自动化测试。既往未记录的激活历史无法从系统补取，不宣称重建历史使用顺序。

### 2026-09-17 — 输入源状态行与底栏重排

- Input Source 标准布局与其他状态行保持相同文字大小、图标列宽、上下间距与分隔线；编码布局同排显示。选择源改为二级列表，仍调用既有选择/焦点恢复流程。
- 底栏使用独立居中布局放置 Apps/Windows/Files，左右为设置图标及 Quit；帮助位于右上角。设置快捷键与悬停/辅助标签保留。
- 构建与 git diff --check 通过。五语离屏预览生成完成，目视检查英文标准、编码首页与输入源二级页：无重叠，居中按钮正确，当前源勾选可见。此次 UI 调整未新增/重复运行单元测试；未声称原生鼠标端到端验证。

### 2026-09-17 — 源码推送前截图与文档同步

- 重新运行 `Scripts/render-readme-previews.sh docs/previews`，生成九个页面 × 五种语言，共 45 张页面预览及两张输入源明暗图谱。检查英文标准/编码首页，全部文件生成成功；README、截图索引与主要文档相对链接校验通过。
- README 改为当前开发版定位、实际底栏/输入源/应用排序/快捷键/项目行为，增加截图索引；工作台定义、产品计划、能力说明、隐私政策同步。历史发布文案与商店素材明确为旧版；不更新 App Store 表单。
- 已通过 `gh release view` 核实当前公开版本仍为 v1.0.1。侧边子菜单尚未实现，明确标记为计划，不以假截图描述完成。
- 最新完整测试：49 项、0 失败（/private/tmp/fusebar-push-tests.log）；之前同一应用源码的构建与签名验证通过。此轮不创建 release/tag，仅提交并 push 开发源码和文档。

### 2026-09-17 — 独立侧边子菜单

- 电池、Wi-Fi、声音、蓝牙、输入源在标准/编码布局中使用各自 NSView 锚点展开独立 NSPopover。锚点不截获鼠标事件。主菜单保持可见，设置/项目等页面仍按原导航。
- 回归测试覆盖子窗口归属判断、同项切换关闭、不同项替换、缺失锚点、Escape 子菜单优先、主菜单关闭联动清理；系统选择器原回归仍通过。
- 真实 AppKit 测试创建独立测试窗口与 NSPopover（非 mock）：屏幕左侧向右展开，屏幕右侧向左展开，子窗口边界在 visibleFrame 内。测试结束清理窗口；未操作用户系统设置。
- `zsh Scripts/test.sh`：52 项、0 失败（/private/tmp/fusebar-submenu-final-tests.log）。最终另加的锚点 hitTest 穿透通过编译；最终构建/签名检查记录见下。
- 五语页面及四张侧边组合布局预览已生成，检查输入源紧凑侧栏；组合图不代表实际锚点位置。真实摆放依据上述 AppKit 测试。未完成跨多显示器或用户实际鼠标逐项操作验收。
- 最终 `zsh Scripts/build.sh` 成功，构建及安装后严格签名检查通过，已替换并启动本机 FuseBar；此轮未提交/push 或创建 release。

### 2026-09-17 — 输入源焦点、外部关闭和图标统一

- 根因：原流程要求 500 ms 内先恢复原应用焦点，超时即报错并跳过 TIS 选择。现用 `yieldActivation(to:)` 交还焦点，恢复为尽力操作；短暂等待后执行实际选择，只有切换调用/读回失败才提示错误，取消请求不继续选择。
- 外部鼠标点击统一显式关闭子菜单与主菜单，包含系统文件选择器；菜单内部点击保持打开。系统选择器仅打开产生的焦点变化仍保留保护，选择器自身不被关闭。
- 新增回归覆盖焦点未恢复仍执行选择、真实选择失败、取消过期请求、主/子窗口内部点击、未知/其他窗口外部点击，以及文件选择器期间外部点击。
- `zsh Scripts/test.sh`：56 项、0 失败（`/private/tmp/fusebar-interaction-tests.log`）。最终 `zsh Scripts/build.sh` 成功（`/private/tmp/fusebar-interaction-final-build.log`）；构建产物及安装副本严格签名检查通过，已替换并启动 `/Applications/FuseBar.app`。
- 底栏按钮 28 pt 点击框、15 pt medium 图案；Quit 改 power。主要状态/输入源/底栏图标统一 primary。重新生成五语预览和侧边布局组合，目视检查英文标准与编码首页：底栏无重叠，图标同色。预览为离屏渲染，不代表真实鼠标验收。
- 自动化测试及构建验证完成；未完成用户桌面实际鼠标输入源切换端到端验证。本轮未提交、push 或发布 release。

### 2026-09-17 — P0 / P1 / P2 控制面板优化

- P0：缩小标题、去口号、单行状态、长名称 tooltip 与辅助详情；主状态行与编码按钮根据独立子菜单选择实时高亮。固定/运行应用沿用前台底色及运行点，固定标记仅悬停出现。
- P1：统一搜索包含已发现应用、明确添加的文件书签、内置操作；最近三条有效记录横排显示，最多保存 20 个标识。搜索查询不持久化。搜索结果支持键盘选择和 Return，状态结果仍打开侧边菜单。文件列表回首页后重载，避免搜索使用过期书签列表。
- P2：低电量/断网图文警示；声音设备名与百分比分开、滑杆旁直接静音；底栏/状态按钮统一 hover、pressed、selected、disabled 与焦点描边，尊重减少动态效果。状态按钮 ↑↓ / Return / →，输入源 ↑↓ / Return，子菜单 ← 返回，保留 Escape 逐级关闭。
- 新增搜索模型测试涵盖跨类别/大小写和重音匹配、空结果、过期目标过滤、去重/顺序、持久化和 20 项上限。完整测试 59 项、0 失败（`/private/tmp/fusebar-ui-final-tests.log`）。最终键盘焦点和横排最近项 UI 调整通过最终构建（`/private/tmp/fusebar-ui-final-build.log`）。
- 五语九页、明暗输入源图谱、四张侧边组合图，以及新增英文深色首页/搜索/空结果/最近操作预览生成完成。目视检查英文标准/编码、法文、深色、搜索与最近项：无重叠；长文字单行截断且有 tooltip。标准示例预览由 352×656 pt 改为 352×492 pt，约减少 25% 高度；尺寸包含预览外边距，实际高度受运行应用数量、权限提示和近期项影响。
- 全部截图均为离屏原生渲染；最近项为隔离偏好中的示例记录。未宣称用户桌面的鼠标/键盘完整端到端验收，也未验证跨多显示器和所有辅助功能组合。
- Hallmark 组件自评（1–5）：理念 4、层级 4、执行 4、产品针对性 5、克制 5、结构变化 4。沿用 macOS 字体、语义色与材质；无网页外壳、无额外运行依赖。
- 最终构建产物及 `/Applications/FuseBar.app` 严格签名检查通过；已替换并启动本机应用。本轮未提交/push 或创建 release。

### 2026-09-18 — 默认中心图标选择

- 新增网络连接 / 声音输出选择，偏好写入 centerIndicator；旧用户及未知值回退网络。声音使用现有公开扬声器符号，随音量/静音变化，无可用输出显示问号。输入源覆盖优先级、外环和底部提示位置保持。网络和声音指标开关各自控制对应中心是否显示，禁用时不绘制错误的额外中性环。
- 五语设置与说明更新，设置预览重新生成，目视检查英文选项无重叠。截图为离屏渲染，未宣称桌面鼠标操作验收。
- 61 项测试、0 失败（/private/tmp/fusebar-center-tests.log），包含新偏好默认值、保存/恢复、非法值回退、选中指标开关、未知/静音/高音量符号。构建通过（/private/tmp/fusebar-center-build.log）。
- 构建及安装副本严格签名检查通过，已替换并启动本机 FuseBar；未提交/push 或发布版本。

### 2026-09-21 — Wi-Fi / 声音 / 蓝牙系统菜单完善

- 系统对照：电脑控制按 ControlCenter bundle ID 与系统路径两次读取都返回 `timeoutReached`；Finder 可读取，但未获得可操作的系统状态菜单。改以 Apple macOS Tahoe 官方控制中心、Wi-Fi、声音、蓝牙说明核对交互。具体来源、差异和能力边界见 [系统菜单对照](SYSTEM_MENU_REVIEW.md)。未把官方资料阅读记作本机菜单实测。
- 三项子菜单消除重复标题与固定空白；统一设备行、状态图标、选中反馈和底部设置入口。Wi-Fi 既有授权后进入菜单按需扫描，刷新保留列表、连接失败保留目标且清除密码；关联标记在状态变化后只读更新，不追加周期扫描。声音菜单增加滑杆/静音、设备插拔与默认输出监听、行内切换进度和音量写失败恢复。蓝牙行明确委托系统管理，没有开放未实测直连或伪造系统电源开关。
- 异步状态：Wi-Fi 请求使用版本号隔离过期结果；关闭面板/失去权限后清除网络缓存。蓝牙权限/电源状态变化优先清除设备名称，并拒绝旧结果。声音操作忙碌时收到设备刷新事件会延后处理，不丢弃事件；设备 UID 校验继续保护音量写入。
- 最终 `zsh Scripts/test.sh` 通过：61 项 XCTest + 2 项 Swift Testing，共 63 项、0 失败。新增回归覆盖蓝牙权限撤销/电源关闭后名称清理、关闭 Wi-Fi 面板后缓存清理；没有扫描或改变用户设备。日志：`/private/tmp/fusebar-system-menus-final-tests.log`。
- 已用 `xcodegen generate` 更新实际工程 `FuseBar.xcodeproj`。最终构建日志：`/private/tmp/fusebar-system-menus-final-build.log`。构建仍有既有 FileShortcuts actor-isolation / InputSources IconRef 弃用提示，无本轮新增编译错误。
- 重新生成五语原生离屏预览，保存三菜单五语、三张英文深色与两张侧边组合，共 20 张相关预览。目视检查三菜单中文、声音/蓝牙英文深色及法文 Wi-Fi：无重叠；所有新菜单文案在五种语言中均存在。设备列表使用示例值；离屏非活动窗口控件着色不代表活动菜单着色。最终仅后续增加的忙碌指示及键盘处理没有改变这些正常态截图。
- 尚未验证：实际鼠标/键盘打开系统菜单逐项对照、真实 Wi-Fi 扫描/连接/电源写入、输出切换与设备拔插、蓝牙连接/断开、VoiceOver 与多显示器组合。未更改用户无线连接或声音设备以完成测试；没有新增运行依赖/权限，未提交、push 或发布。
- 最终构建及 `/Applications/FuseBar.app` 严格签名检查通过；旧应用备份至 `/private/tmp/FuseBar-before-system-menus.ojxOEF/FuseBar.app` 后完成替换。电脑控制启动新应用时 AX 读取仍超时，但进程核实已从 `/Applications/FuseBar.app/Contents/MacOS/FuseBar` 运行（PID 2941）。这只证明新应用启动，不代表原生菜单点击验收完成。

### 2026-09-21 — 蓝牙直接连接与 HC3 名称修正

- 用户明确要求设备行直接连接，已将点击从系统设置跳转替换为公开 `IOBluetoothDevice.openConnection` / `closeConnection`。后台串行执行，限制重复操作，连接/断开过程在对应设备行显示；以实际连接状态和刷新列表双重核验，不乐观勾选。失败留在原菜单，底部仍可打开系统设置。配对与电源控制不变。
- 真实名称根因已复现：同一设备的 IOBluetooth `name` 与 `nameOrAddress` 均为 `AirPods Pro`，系统信息与 CoreAudio 名称为 `HC3`。在使用应用相同 bundle ID、Apple Development 签名和沙箱权限的独立验证程序中，系统信息命令返回空蓝牙列表，不能作为运行时方案；CoreAudio 的 Bluetooth `address:output` UID 精确匹配该设备地址，返回 HC3。
- 新名称解析器只接受 Bluetooth / Bluetooth LE 输出且 UID 为完整设备地址加 `:output`，不按型号名或部分地址猜测；未知格式回退原蓝牙名称。别名仅本机 UserDefaults 缓存，在设备断开时仍可显示，重新连接读取新名称，取消配对后清理。主页蓝牙摘要和设备子菜单共用解析路径。未新增私有 API、权限、外部依赖或运行时系统信息命令。
- 沙箱生产代码验证输出：`Raw name: AirPods Pro; resolved name: HC3; connected: true`；`PASS: production client resolves the paired headset to HC3 inside App Sandbox.` 验证程序 `/private/tmp/FuseBarBluetoothProbe.app`，只读运行未切换任何设备。
- `zsh Scripts/test.sh`：61 项 XCTest + 10 项 Swift Testing，共 71 项、0 失败。新增 8 项覆盖连接/断开目标、真实回读与成功命令不一致、失败保留、重复点击、操作期间关电源后的过期结果、禁止/不存在设备、精确音频身份匹配、别名持久化/改名/歧义与取消配对清理。日志 `/private/tmp/fusebar-bt-direct-tests.log`。
- `xcodegen generate`、`zsh Scripts/build.sh` 和严格签名检查通过；构建日志 `/private/tmp/fusebar-bt-direct-build.log`。五语权限说明、本地名称缓存隐私说明和蓝牙预览更新，中文预览已目视检查；均为离屏示例数据。
- 已替换 `/Applications/FuseBar.app`，旧版备份 `/private/tmp/FuseBar-before-bt-direct.3gr5fR/FuseBar.app`。电脑控制启动后仍无法读取 AX 菜单，进程启动另行核实；未声称实际鼠标点击已经验证。
- 已请求仅对 HC3 做一次短暂断开/重连与音频输出恢复验证；截至此记录尚未执行，等待用户确认。也未对键盘、鼠标、BLE 或其他硬件进行写入验证。命令链路连接不等于所有音频 profile、默认输出切换或声音播放都已验证。

## Wi-Fi authorization / scan and paired audio output repair — 2026-09-21

- Reproduced with a same-team signed App Sandbox probe: newly created CLLocationManager initially returned authorization 0, then 3 after its main run loop settled. With the previous entitlements, CoreWLAN returned no interfaces and sandboxd reported `deny mach-lookup com.apple.airportd`. Adding only the standard network-client entitlement restored en0, a visible current SSID, and 79 named scan results. No coordinates, network names, device addresses or credentials were written to the validation log.
- Repeated with production StatusStore, SystemReader and WiFiPanelStore inside the signed sandbox: authorization allowed, SSID visible, 61 actual nearby network rows, failed=false, busy=false. Counts vary by scan. Production scan uses the long-lived authorization state. Log: `/private/tmp/fusebar-wifi-sound-probe.log`.
- Production audio choices contained exactly one HC3 while no live HC3 output existed, with a connection action. The projection with all CoreAudio routes removed retained HC3; that specific projection is a fixture, not a hardware disconnection test.
- **Live HC3 connection verified** using production BluetoothAudioConnection inside the signed sandbox. Initially connected=false; connection and selection returned no error; CoreAudio read back currentOutput=HC3 and the exact matching output UID selected=true. No test disconnection, Wi-Fi association change, or keyboard/mouse operation was performed. Log: `/private/tmp/fusebar-hc3-connect.log`.
- `zsh Scripts/test.sh`: 61 XCTest + 15 Swift Testing = **76 tests passed**. Added cases cover disconnected audio-device visibility, keyboard exclusion, exact-address deduplication and selection, delayed route availability, route timeout, connection/selection errors and unpaired targets. Log: `/private/tmp/fusebar-wifi-sound-tests.log`.
- Ran `zsh Scripts/build.sh` again after tests to remove test-host sandbox exceptions; verified the final app has App Sandbox + standard network-client entitlement, no temporary exceptions. Build and strict signature verification passed; `git diff --check` passed.
- Installed updated app at `/Applications/FuseBar.app`; previous copy retained at `/private/tmp/FuseBar-before-wifi-sound.oUpY75/FuseBar.app`. CUA launch invoked successfully at the process level but its menu-only accessibility snapshot timed out again. These are production API/hardware validations, not a claim that GUI click traversal or system-menu visual comparison passed.

## Reported menu unresponsiveness — 2026-09-21

- Investigated installed FuseBar PID 54666 in place; did not restart it or alter product code during this investigation.
- A 5-second `/usr/bin/sample` capture (`/private/tmp/fusebar-hang-sample.txt`) showed the main thread waiting normally in the AppKit event loop throughout. Background Wi-Fi/Bluetooth reads completed; no sampled main-thread lock wait or hardware API blockage was observed. This cannot rule out an earlier transient stall.
- Attached LLDB to the signed debug build and traced AppDelegate.togglePanel / closeAllMenus. User clicks reached togglePanel, created the hosting controller, installed menu dismissal monitors, and subsequent toggles reached the expected close path. The user then confirmed the menu could open normally. Removed all breakpoints and detached; process remained running.
- CUA getApp still timed out for the menu-only app, including after the user confirmed it was responsive. A CUA timeout is therefore not evidence of a FuseBar hang.
- The original failure was not reproduced or explained; no speculative code change or confirmed bug-fix claim was made. Existing unit/hardware test results do not establish GUI responsiveness. Further diagnosis requires a trace captured while the actual failure is present.

## Responsiveness risk fixes — 2026-09-21

- Removed synchronous input-source, application-metadata and login-item refreshes from the menu's pre-show path. Application metadata/bookmark reads now execute on a serial background queue, with cached presentation, at most one follow-up refresh, and stale-result rejection. Application icons load off-main with a bounded cache; input-source icons are reused until enabled sources change.
- CoreAudio listener installation/removal and device-property reads now run on a dedicated serial observation queue. Bursts are coalesced over 50 ms; session/facade generations reject late callbacks after stop/rebind. The main actor only receives completion notifications.
- Bluetooth audio connection/route waiting now runs on its own queue. Volume writes have one in-flight operation plus one replaceable latest request; pending values and stale completions are invalidated on output selection. Both main and sound menus disable volume while audioBusy. Repeated audio reads are also coalesced.
- Added four deterministic Swift Testing regressions with deliberately blocked fake backends: main actor progresses while listener installation is blocked; 100 device callbacks cause one rebind and stopped callbacks cannot resurrect registration; 250 queued volume values reduce to initial/latest; switching output drops pending old values/completions; application metadata reads run off-main and a removed pin cannot return through a late result (the latter cases are grouped into four test functions).
- Default `zsh Scripts/build.sh` and `zsh Scripts/test.sh` could not proceed because the previously used Apple Development signing identity is no longer available with its private key. `security find-identity -v -p codesigning` listed distribution identities only. Project signing settings were preserved.
- Used an isolated **ad-hoc test build only**, at `/private/tmp/FuseBarResponsivenessBuild`, via xcodebuild with `CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM=`. Build passed and the final complete suite passed: **61 XCTest + 19 Swift Testing = 80 tests**, zero failures. Log: `/private/tmp/fusebar-responsiveness-final-tests.log`. This is not an equivalently signed production/hardware permission validation. No temporary signing exceptions or test build were installed over `/Applications/FuseBar.app`.
- `git diff --check` passed. No new runtime dependencies or product permissions. Existing FileShortcuts actor-isolation and IconRef deprecation warnings remain. These changes address reviewed blocking risks; they do not establish the root cause of the earlier unreproduced transient menu report.

### 2026-09-21 — 死锁风险加固、底部数字显示与电量圆环着色

- 并发审查覆盖全部 Sources：未发现 ABBA 锁序或主线程同步等待（全仓库无 `dispatch sync`/信号量跨队列等待）。修复两处结构性风险：1）CoreAudio 属性监听器的安装/移除原先运行在 HAL 投递回调的同一串行队列上，现将投递队列与控制队列分离（`AudioObservationWorker`），`AudioObjectRemovePropertyListenerBlock` 不再从自身投递队列调用；既有 50ms 合并、revision 失效逻辑与四个阻塞假后端回归全部保持。2）`removeDismissalMonitors` 可由事件监视器自身回调经 `closeAllMenus` 触发，NSEvent 监视器的移除改为摘引用后在下一 runloop 执行，避免重入变更 AppKit 分发列表。`SystemBluetoothDeviceClient.setConnected` 在静态 `commandLock` 内等待蓝牙状态稳定（≤2s）为刻意的跨队列串行化，无锁序循环，保留不改。
- 新增底部指示偏好 `bottomIndicator`（状态提醒与音量四点 / 电量百分比 / 音量百分比，键 `bottomIndicator` 持久化）。选择数字后圆环底部常显所选百分比，对应指标不可用或对应指示被隐藏时回落到默认提醒/四点管线。设置页"在圆环中显示"区新增选择器，五语文案各增 5 键（每目录现 307 键，目录间键一致）。
- 圆环着色遵循 macOS 系统电池逻辑：充电为绿色，电池供电且 <10% 为红色，其余保持原墨色；仅作用于弹窗/图谱等彩色上下文，菜单栏 template 图标保持单色（`batteryRingTint` 默认关闭）。
- `zsh Scripts/test.sh`：86 项全部通过（新增 7 项：数字模式取值/回落/隐藏指示、raw value 回环、充电-严重低电-仅低电着色边界、无电池不着色）。`zsh Scripts/build.sh` 成功；`git diff --check` 通过。
- `Scripts/render-readme-previews.sh` 重新生成 64 张五语预览。另用一次性离屏渲染（滚动到设置页底部 + 五场景圆环）目视确认：Bottom slot 选择器与说明完整无截断；normal/charging/critical 分别为原色/绿/红，底部数字 82/42 显示清晰。离屏渲染不等于实机菜单栏像素验证。
- 开发签名排查：`security find-identity -v -p codesigning` 列出 8 个有效身份（含 Apple Development A5BC7FE4…，OU=N9Q47Y2LQ4，有效期至 2026-10-29）；`security verify-cert` 链到 login 钥匙串 WWDR G3（2030 到期），OCSP 未吊销。本会话 Debug 与 Release 构建均以该 Apple Development 身份签名成功。上一条目记录的"开发身份不可用"为当时受限环境的钥匙串访问问题，非证书失效；证书 2026-10-29 到期，届时需在 Xcode 账户续期。System 钥匙串中存在 2013 版已过期 WWDR 中间证书（SKI 88:27:17:09…），不在本证书链上，未发现自定义信任设置，保留未动。
- 已删除 `/Applications/FuseBar.app` 旧安装（今日 0:34 签名的 1.1.0(3)），以本会话 Apple Development 签名的新 1.1.0(3) 构建替换，`codesign --verify --deep --strict` 通过（Team N9Q47Y2LQ4），无隔离属性，启动确认进程运行。用户偏好 plist 未触动。仓库 build/ 与 DerivedData 中的旧构建产物为编译输出而非安装，未删除。

### 2026-09-21 — 蓝牙二级菜单被全局监视器误关：根因、修复与 recent 芯片移除

- 用户报告点击蓝牙行有时直接关闭一级菜单、有时 recent actions 消失后二级菜单才展开。合成点击(NSApp.postEvent 全高扫描、AXPress、CGWindowList 轮询)无法复现；改为在产品内临时植入 UIProbe 文件日志（容器内 FuseBarProbe.log；系统 log stream 会把 NSLog 动态串脱敏为 `<private>`），由用户实际点击复现。
- 日志证据（两例失败）：落在主弹窗内（LOCAL down root=true）的同一 mouse-down 先被 `addGlobalMonitorForEvents` 回调当作外部点击触发 `closeAllMenus`，事件 7–10 ms 后才到达本地分发，行点击来不及执行；失败轮面板打开瞬间 `makeKey` 未生效（key=false），与"激活/键状态切换期，落在自家窗口的激活点击会泄漏给全局监视器"的 AppKit 行为吻合。成功轮锚点均有效、`popover.show` 成功。
- 修复：全局监视器判定外部点击前先做屏幕坐标命中测试——`pointFallsInsideOwnPanels`（主弹窗窗口 frame + SideSubmenu 新增 `frameContains`）命中即忽略；状态按钮原有守卫保留。新增回归测试 `testOwnPanelHitsAreNotOutsideClicks`（复用 SubmenuPopover 替身）。用户实测确认不再出现整面板关闭。
- 按用户要求移除首页"最近操作"recent 芯片：`showingSearchResults` 仅在输入查询时为真，搜索结果区不再有空查询分支；输入时的结果列表与键盘导航保留；菜单动作历史记录逻辑保留但不再显示。预览脚本移除 recent 页并删除 recent-en.png，README/previews 索引同步。临时 UIProbe 探针全部移除。
- 开发签名"不可用"根因同日实锤：钥匙串搜索列表被改写为 ios-signing.keychain-db（login.keychain-db 被移出，伴随移动设备描述文件于 23:33 更新），codesign/xcodebuild 按默认搜索列表找不到 Apple Development 身份并误报缺少旧式 "Mac Development" 证书；证书与私钥完好。已将 login.keychain-db 恢复至搜索列表首位（保留 ios-signing）。若复发，先执行 `security list-keychains` 检查，勿误判证书失效。证书 2026-10-29 到期。
- `zsh Scripts/test.sh`：87 项全部通过；`zsh Scripts/build.sh` 成功；安装至 /Applications 并以 Apple Development 签名验证通过、已启动。五语预览重新生成。
- 状态行与输入源行的子菜单指示符由 `chevron.right` 改为 macOS 原生菜单的实心三角形 `arrowtriangle.right.fill`（8 pt、tertiary 色）；Wi-Fi 面板"其他网络"折叠箭头属于展开/收起语义，保留 chevron。87 项测试通过，构建安装并重新生成五语预览。

### 2026-09-22 — 选中行分割线隐藏与子菜单三角锚点

- 状态列表五条行间分割线改为条件显示：任一相邻行被选中（二级菜单展开）即隐藏，圆角高亮胶囊不再与全宽分割线相交；行尾指示符沿用 macOS 原生实心三角形。
- 用户报告电池二级菜单与一级面板接合处“指向部分不是三角形”。复现与逐像素追踪确认几何：NSPopover 子菜单与主面板右缘完全齐平、顶边与锚点行底边相接，接合处由两个圆角形成月牙形缺口。新增 `AnchorPointerView`：弹窗展示后在接合口叠加一个 9×13 pt 的材质三角小窗（NSVisualEffectView .popover 材质、CAShapeLayer 三角遮罩、忽略鼠标、与弹窗同层级），尖端指向父行/一级面板；行中心被钳制在弹窗高度内，屏幕边缘翻转时自动镜像方向；关闭时随弹窗一起移除。
- 期间钥匙串搜索列表再次被改写（同前根因），恢复 login.keychain-db 后构建正常。
- 87 项测试通过；构建、严格签名验证通过并安装；五语预览重新生成。三角锚点为真实 NSPopover 场景的离屏复现验证，非实机鼠标验收。

### 2026-09-22 — 状态行分割线移除、apple-design 审查修复与代码清理

- 按用户实测反馈（条件隐藏分割线未达预期），状态列表五条行间分割线全部移除，行间只保留圆角胶囊高亮，与 macOS 原生菜单一致。此前的条件隐藏方案已删除。
- 依据 emilkowalski/skills 的 apple-design skill（WWDC 设计原则提炼）审查 UI/UX 并逐项处理：§1 响应——SystemControlsView 系统功能行、日历/天气/快捷指令行、应用管理页 applicationRow 主按钮由 .plain 改为 MenuButtonStyle，获得即时悬停/按压反馈；§16 一致性——设置页与引导页 7 个导航按钮统一为行样式，主面板错误提示与子菜单 MenuNotice 统一为橙色感叹图标 + 次要色文字（原先红色文字与子菜单两套样式）；§14 减弱动态——MenuButtonStyle 悬停动画已尊重 reduceMotion，确认无需修改；§7 空间一致——子菜单三角锚点沿用上一轮实现；§12 材质——弹窗内容 .regularMaterial 叠加于 NSPopover 材质之上属同材质层叠，预览渲染依赖该背景，评估后保留并在本报告注明。
- 代码清理：移除 recent 芯片删除后遗留的死代码——MenuSearchHistory 类、全部 history.record 调用、MenuSearchModel 的空查询 recents 分支与 "menuRecentActions" 读写；测试同步更新（空查询无结果、去重保留）。
- `zsh Scripts/test.sh` 通过（86 项，较上轮少 1 项为移除的 history 测试）；构建、严格签名验证通过并安装；五语预览重新生成；`git diff --check` 通过。

### 2026-09-23 — 无用本地化键清理与收尾安装

- 以 `L("…")` 字面键与五语目录全量比对,移除 28 个无代码引用的历史键(含"最近操作"、旧启动器/窗口文案、旧 Wi-Fi/蓝牙占位提示等),每目录由 307 键降至 279 键,目录间键一致性与格式占位测试通过。
- 86 项测试通过;构建、严格签名验证通过,已替换安装并启动。InfoPlist.strings 为系统权限弹窗所用,未改动。

### 2026-09-24 — 选中行上下"宽分割带"根因修复：系统焦点光环

- 用户报告点击菜单项后选中行上下各出现一条全宽水平色带（截图为 Wi-Fi 行）。审查 SwiftUI 源码无任何全宽横条绘制；状态行间 `Divider()` 已在前轮全部移除。色带颜色与选中态填充一致但直角、贯穿面板全宽，怀疑为系统级叠加。
- 根因定位（独立复现 harness + 变体矩阵）：逐字复制 MenuButtonStyle 与 statusRow 修饰符链（buttonStyle → padding(8) → SideSubmenuAnchor → focusable/focused），装入 NSStatusItem + 父 NSPopover + 子 NSPopover 的真实弹窗结构，用 `screencapture -l` 抓合成后窗口像素对比：
  - 键盘聚焦 + 选中（等价用户点击场景，`.focusable()` 行点击即取焦）→ 横带复现，与用户截图一致；
  - 仅选中、无键盘焦点 → 干净圆角胶囊；
  - 行级 `.focusEffectDisabled()` → 横带仍在；递归设置全部子视图 `focusRingType = .none` → 仍在（排除 AppKit 焦点环）；
  - 根容器 `.focusEffectDisabled()` → 横带消失。
  结论：横带是 macOS 26 系统焦点光环画在焦点视图外圈所致，非仓库代码、非子菜单源矩形指示（锚点缩到 4×4 后横带仍在）。
- 修复：`PopoverView` body 根部加 `.focusEffectDisabled()`（部署目标 macOS 14 可用）。主面板、侧边子菜单、设置页等全部页面共用该视图，一处覆盖所有可聚焦行；应用自绘选中/焦点视觉（MenuButtonStyle `selected || focused` 圆角描边）不受影响，↑↓/Return 键盘导航与搜索框聚焦保留。
- 真机验证：debug 构建临时写入 `quickOpenShortcut`（⌃⌥⌘G）经 CGEvent 开面板，真实鼠标点击 Wi-Fi 行复现"点击 → 选中 + 子菜单展开"场景，`screencapture -l` 抓主面板：选中行仅剩圆角胶囊与 1px 描边，上下横带消失；子菜单与三角锚点正常。验证后临时快捷键偏好已删除、调试实例退出、/Applications 安装版恢复运行。
- `zsh Scripts/test.sh`：86 项全部通过（61 XCTest + 25 Swift Testing，与上轮一致）；`zsh Scripts/build.sh` 成功。

### 2026-09-24 — 系统权限弹窗期间不再关闭菜单

- 用户报告：申请蓝牙/定位（Wi-Fi 网络名）权限时，系统权限弹窗一出现菜单即被关闭。根因：弹窗宿主 UserNotificationCenter 进程取得激活 → FuseBar `didResignActiveNotification` 观察者执行 `closeAllMenus()`；随后点击弹窗"允许/不允许"又落入全局外部点击监视器，再次触发关闭。两条路径都会关。
- 修复：AppDelegate 新增可注入检测 `isPermissionAlertShowing`（生产实现为静态判定 `permissionAlertShowing(frontmostBundleID:onScreenOwnerNames:)`：前台 bundle id 为 `com.apple.UserNotificationCenter`，或 CGWindowList 屏上窗口属主含 "UserNotificationCenter" 即视为弹窗期间），并在两处守卫：resign-active 观察者弹窗期间不关闭；全局外部点击监视器不把弹窗上的点击当作"用完菜单"。回答弹窗后菜单保持打开以展示刷新后的状态；此后正常外部点击、状态项切换、Escape 仍按原逻辑关闭，通知横幅宿主 "NotificationCenter"（不同进程）不会误报。
- 测试：新增 2 项——弹窗期间 resign-active 不关闭、弹窗消失后恢复原有关闭行为；判定函数对前台 bundle id / 屏上窗口属主组合（含大小写不敏感与 NotificationCenter 区分）的判定。共 88 项（63 XCTest + 25 Swift Testing）全部通过；`zsh Scripts/build.sh` 成功。
- 真机端到端验证受限于会话中途显示器布局变化：外接屏断开后 FuseBar 状态项进入内建屏刘海收纳区（屏幕窗口列表无该项、`button.window` 为空导致 `popover.show` 无操作），程序化手段无法打开面板，真实 TCC 弹窗场景未能端到端驱动。CGWindowList 属主采样已实测可用（正确列出 Control Center 等进程）；判定所依据的 TCC 弹窗宿主（UserNotificationCenter / com.apple.UserNotificationCenter）为 macOS 固定行为。待用户实机点一次"允许读取蓝牙状态"确认：弹窗出现与点击回答期间面板应保持打开。

### 2026-09-24 — Wi-Fi 授权回答后菜单保持打开；音量条并入选中输出设备行

- 用户报告：蓝牙授权弹窗点"允许"菜单不关闭（符合预期），但 Wi-Fi（定位）授权弹窗点"允许"后菜单被关闭。根因：CoreLocation 授权弹窗窗口归属本应用进程（不同于蓝牙弹窗托管在 UserNotificationCenter），点击"允许"落入 AppDelegate 本地事件监视器，`dismissForOutsideClick` 把该未知自有窗口当作外部点击关菜单；既有 `isPermissionAlertShowing` 判定只识别 UserNotificationCenter，覆盖不到本进程弹窗。
- 修复：StatusStore 新增 `networkNamePermissionInFlight`（`requestNetworkName` 发起 `requestWhenInUseAuthorization` 前置位，`locationManagerDidChangeAuthorization` 回调清除）；AppDelegate 新增可注入 `isLocationPermissionInFlight`，本地鼠标监视经新方法 `handleLocalMouseDown(window:)`，授权待答期间不把自有窗口点击当作关闭。
- 主面板状态页声音区块：独立音量条行与"声音"状态行合并为单行——静音按钮 + 音量滑块（居中伸展）+ 输出设备名与 chevron（最右，点击打开声音子菜单）；声音子菜单（SoundPanel）布局保持原状。
- 测试：新增 `testLocationConsentClickInOwnAlertWindowKeepsMenusOpen`（待答期间自有窗口点击不关菜单、回答后恢复关闭行为）。`zsh Scripts/test.sh` 全部通过；`zsh Scripts/build.sh` 成功。真机授权弹窗场景未端到端驱动（需真实 TCC 弹窗），待用户实机确认：Wi-Fi 页点"允许网络名称"→ 弹窗点"允许"后面板应保持打开并刷新网络列表。
- 应用页搜索现覆盖已安装应用：扫描结果 `installed`（/Applications、/System/Applications，沙箱只读可达，无需新权限）在输入关键词时作为"已安装"区列出，排除已固定/运行中重复项；空态判断同步更新。新增五语"已安装"文案，搜索框占位文案改用既有"搜索应用"。沙箱下 `homeDirectoryForCurrentUser` 返回容器路径，真实 ~/Applications 不在扫描范围（如需覆盖须经用户授权的 security-scope，不是 TCC 权限）。构建与测试通过，已重装 /Applications。
- 主面板搜索结果的 App 条目此前固定用 SF Symbol `app`（圆角方块轮廓），现按 `destination == .application` 改用 `ApplicationIcon` 异步缓存加载真实图标。构建与测试通过，已重装 /Applications。
- 搜索结果行与应用页列表行规格对齐：图标 28×28（含非 App 类符号位）、行内边距 horizontal 8 / vertical 4，行高约 36，与滚动区每行 36 的高度计算一致。构建与测试通过，已重装 /Applications。

### 2026-09-25 — 应用图标消除占位符闪烁

- 根因：`ApplicationIcon` 恒以 nil 起步、`.task` 异步加载，NSCache 命中也要绕 worker 队列，面板每次重建视图树就闪一帧 `app.dashed`。
- A：`ApplicationIcon` init 同步查 `ApplicationIconCache.cached`，命中即首帧渲染；`.task` 仅在无缓存时异步加载。B：`ApplicationShelf.refresh` 完成后在 worker 预热 running + favorites 图标进缓存；`countLimit = 256` 移至缓存创建处。构建与测试通过，已重装 /Applications。
- 菜单栏圆环底部开口 80° → 110°（弧起角 130°→145°、扫角 280°→250°）；底部元素随开口加深下移 17.7→18.1，音量四点分布加宽（起始角 117°→125°、步进 18°→23°）。经 `--render-gallery` 离屏渲染目视确认各状态无碰撞（模拟渲染，非真机截图）。测试通过，已重装 /Applications。
- 主面板声音行 source 名不再定宽：去掉 `.frame(maxWidth: 130)`（该修饰符会吃满上限导致短名浪费空间），Text 改为内容自适应、超长截断；音量滑块加 `minWidth: 80` 保底。构建与测试通过，已重装 /Applications。
- 危急电量（<10% 且未接电源，`battery.critical`）时菜单栏状态项加宽为 variableLength，图标旁显示内嵌 `battery.25percent` 模板符号 + 等宽半角数字百分比；危急解除后清空 title、恢复 28 固定宽度。符号与数字均随菜单栏深浅外观自动反色，无新增权限、无通知。真机低电场景未验证（需真实 <10% 电池），逻辑分支由既有 `critical` 判定驱动。构建与测试通过，已重装 /Applications。

### 2026-09-25 — 全面清理重构：死代码删除与重复代码合并（UI 像素级不变）

- 死代码删除（均经引用核查为零调用方）：`PopoverView.performSearchEntry` 中 5 个被上方 `statusPages` 提前返回屏蔽的 `page = .battery/.wifi/...` 分支，及 `mainContent` 中电池/声音/Wi-Fi/蓝牙/输入源 5 个不可达整页分支（真机、渲染脚本、画廊三条路径均走子菜单；`Page` 枚举保留，渲染脚本仍引用）；`QuickAction.help`；`StatusStore.updatedAt`（只写不读）；`KeyboardSource.icon`（只写不读，图标缓存简化为仅存 template）；`searchResultButton` 恒为 false 的 `compact` 参数；`ApplicationShelf.scanning` 由 @Published 降级普通变量；五语各删 3 个孤儿键（"搜索常用和运行中的应用"、"打开系统应用启动器（Apps 或 Launchpad）"、"打开 Mission Control，查看所有窗口"）。
- 重复代码合并（共享组件，行为不变）：`SystemMenuComponents` 新增 `MenuListRow`/`MenuRefreshButton`/`menuListHeight`，三面板（Wi-Fi/蓝牙/声音）设备行、刷新按钮、列表高度上限统一；声音控件抽出 `VolumeEditModel`（含输出设备 UID 防串写守卫，首页行同步获得该防护）+ `MuteButton`（图标尺寸参数化保持两处像素不变）+ `MutedNotice`；`menuRowFocus` 修饰符收编 8 处 →/Return/↓/↑ 键盘导航四件套；`ScopedBookmark` 统一 4 文件安全作用域书签创建/解析（挂载选项差异参数保留）；`volumePercent` 统一音量百分比取整（修正首页滑杆辅助功能值未四舍五入的不一致）；`WiFiStatus.bars(forRSSI:)` 消除 `NearbyNetwork.signalFraction` 对构造状态对象的反向依赖；`nameIsBefore` 比较器 ×4；`ApplicationShelfModel.gridTiles` 提取首页网格 12 格截断逻辑（注意：既有测试专用的 `compact` 是"仅运行中"语义，与首页网格语义不同，未混用）；`LatestVolumeWriter` 删除生产未用的默认 queue 参数；`StatusStore` 两处 `AudioOutput.choices` 调用合并；默认设备名 `L("声音输出")` 提为 `defaultAudioDeviceName`。
- 刻意不动：音频双读路径（SystemReader ↔ StatusStore soundRevision）与 6 处异步 revision 样板（语义各有差异，统一抽象风险大于收益）；observer teardown 三处（Notification Center 类型不同：default/NSWorkspace/Distributed）；`ApplicationShelfModel.stable`/`StatusSnapshot.headline` 等测试锁定的行为契约；`AudioChangeMonitor.registeredPropertyCount` 测试钩子；OrbView/SideSubmenu/AnchorPointerView 展示逻辑。
- 工程与资产：删除未跟踪的改名残留 `MergeBar.xcodeproj/`；`project.yml` 移除 `MACOSX_DEPLOYMENT_TARGET` 重复项、`ASSETCATALOG_COMPILER_APPICON_NAME`（无 .xcassets）、`ENABLE_APP_SANDBOX`（entitlements 为准，构建产物 entitlements 核验含 sandbox 及全部能力）；`xcodegen generate` 后构建通过；删除零引用的 `docs/previews/coding/`（7 张过期渲染图）、`interface-preview.png`、`orb-gallery-*.png`。
- 验证：`zsh Scripts/build.sh` 成功；`zsh Scripts/test.sh` 89 项全部通过（64 XCTest + 25 Swift Testing）；`Scripts/render-readme-previews.sh` 用 git worktree 检出重构前 HEAD 与当前代码背靠背各渲染一次（同环境消除运行中应用差异），62 张输出中 60 张逐字节一致，仅 `system-*.png` 2 张在时钟文本位置（12×16/45×16 像素框）因 TimelineView 跨分钟而异——均为离屏模拟渲染，非真机截图。UserDefaults 键全量保留。
- 重装记录：清理重构后 Debug 构建经 ditto 换入 /Applications/FuseBar.app，`codesign --verify --deep --strict` 通过（Apple Development: Huang Lizhuo，Team N9Q47Y2LQ4），`com.clothpath.mergebar` 偏好保留，`open -a FuseBar` 正常启动。

### 2026-09-25 — Onboarding 只显示一次 + guide 汇聚动画

- Onboarding：`onboardingComplete` 改为 guide 首次**出现**即写入（`onboardingDue` 每次打开面板时从 defaults 初始化一次，控制显示；持久标记在 onAppear 落盘，preview 守卫不变）。用户用 Esc/外击关闭、点页内任何入口（含底栏齿轮，旧行为会被 onboarding 条件挡住）都视为已看过；键盘 ← 离开同样结束引导。`?` 手动进入不受影响。三个 guide 按钮不再承担置位职责，仅导航。
- 汇聚动画（参考 MIT 许可的 CircleStatusBar 逐帧架构，本地重实现）：新增 `OrbMorphAnimation.swift`——`OrbMorphPose(time:)` 纯函数 + `OrbMorphChoreography` 时间轴（2.6s：蓝牙淡出 → 喇叭化为 4 音量点沿贝塞尔弧飞入环底 → wifi 飞入中心带阻尼回弹 → 电池收缩 → 数值弧生长 → 背景轨道淡入 → 末段 0.3s 交叉溶解到真实 OrbView）+ 纯函数缓动工具箱。orb 几何提为 `OrbGeometry` 共享常量（OrbView 与动画单一事实来源），最终画面逐项落在真实 orb 几何上（像素测试断言）。
- 驱动：`TimelineView(.animation)` + 每次进入 guide 重播；Reduce Motion 与 preview（画廊/README 渲染）走原静态行——离屏渲染窗口的 TimelineView 不跳帧，preview 静态路径同时保证 guide-*.png 渲染与既有版本一致（实测：图标行与文本逐字节相同，仅两处 orb 有 46/8 个抗锯齿边缘像素亚像素差异）。
- 验证：新增 OrbMorphTests 4 项（起点=图标行、终点=OrbView 几何逐项相等含 2 实心点、时间轴单调、缓动原语），共 93 项测试全绿；屏上冒烟 harness（真实窗口 + 定时抓帧）确认时间轴跳帧、early 帧含 4 图标、final 帧为带底部开口环 + 中心 wifi + 四点的单一 orb；视觉模型复核 final 帧符合预期。模拟渲染与离屏冒烟均为非实机交互验证。
- 重装记录：Debug 构建换入 /Applications/FuseBar.app，codesign 校验通过（Team N9Q47Y2LQ4），偏好保留，正常启动。真实 onboarding 流程需全新 defaults 才会触发，未在用户环境重置偏好验证（避免改动用户数据），待自然场景观察。

### 2026-09-25 — Hero 满电居中 + 消除结尾沉降 + guide 页精简

- Hero 快照改为 `StatusSnapshot.hero`（level 100）：值弧走满 250° 扫角（底部开口保持设计），预览静态行同样显示满电环。
- 合并目标改为水平居中（`orbCenter.x = width/2`，原为靠右）。
- 结尾沉降根因：真实 OrbView 的环心在 22 单位空间位于 (11,10)，即帧中心上方 1×scale（32pt 帧约 1.45pt）；交叉溶解时 OrbView 以帧中心对位导致完成后环心上跳。修复：新增 `layout.orbFrameCenter`，OrbView 帧中心下移 (22/2−10)×scale 使环心精确落在 pose 的 orbCenter。屏上冒烟验证：t=2.49s（溶解将尽）与 t=3.47s（定格）两帧 0 像素差、亮色簇 x 中心=窗口正中。
- guide 页精简：移除长图解段（动画本身已演示映射，键"外环读电量…"成为孤儿并从五语删除）、"系统功能/管理常用应用/快速打开快捷键"三个导航按钮与"Dock 自动隐藏设置"按钮；保留标题、动画、"保留重要状态，收起重复图标。"、隐藏原生图标指引、打开菜单栏设置、开始使用。去掉 ScrollView 与 420 定高，页面高度自适应（渲染 1138→932px）。"快速打开快捷键"与"Dock 自动隐藏设置 ↗"仍被设置页/快捷键视图使用，键保留。
- 验证：93 项测试全绿（pose 测试改用 .hero 并新增满电/居中/环心偏移断言）；背靠背 worktree 渲染对照 57/62 逐字节一致，仅 5 张 guide 页因改版不同；docs/previews/guide-*.png 已用新渲染更新；重装 /Applications（codesign 通过，Team N9Q47Y2LQ4）。

### 2026-09-25 — 应用访问收敛：移除固定体系，首页纯运行网格 + 搜索，右键新增强制退出

- 范围：首页应用区改为仅“运行中的应用”（最近使用排序，prefix 12 格，无省略号/无"+"按钮）；删除独立应用管理页（Page.applications）、“首页包含固定应用”开关、“管理常用应用”入口；ApplicationShelf 移除 pins/bookmarks/favorites/addApplication/togglePin/move/isPinned/applicationURL，读取仅运行应用；`searchable` = 运行 + 已安装（搜索可打开，不允许固定）。右键菜单：移除固定/取消固定/前后移动，保留隐藏/显示/在 Finder 中显示，新增“强制退出”（forceTerminate，读回确认，失败报“系统未接受强制退出，请重试。”）。旧偏好键停止读写（数据保留）。
- 本地化：删除 18 个孤儿键×5 语言（固定/管理/移动/已安装等），新增“强制退出”与错误文案×5。
- 验证：89 项测试全绿（ApplicationShelfTests 重写为运行语义、删除 pin/compact/moving 用例，ControlTests 应用元数据并发测试改经 refresh/stop 驱动并修正 reads 精确相等断言为 ≥）；背靠背渲染对照：status 页差异精确限定在网格标签行（y141-161@2x），coding/search/settings/side 为同因预期差异，guide 为上一轮未提交改版，其余一致。docs/previews 已更新 22 张代码相关图（回滚 7 张环境噪声图）。PLAN.md 已记录范围变更。重装 /Applications（codesign 通过）。


### 2026-09-27 — 移除宣传视频工程

- 删除 `videos/`（HyperFrames 启动视频工程，34 个跟踪文件，约 20 MB），仓库不再携带视频源文件；已发布的 release 附件（v1.0.1 的 mp4）不受影响。
- README 移除视频链接与指向 `videos/fusebar-launch/THIRD_PARTY_NOTICES.md` 的致谢句；CircleStatusBar 署名保留。历史验证记录中对该目录的引用保留作为存档。

## 2026-09-27：README 预览重新渲染（1.2.0）

- 环境：macOS 26.7 (25G229)。`xcodebuild` Debug 构建成功（exit 0），`Scripts/render-readme-previews.sh docs/previews` 成功（exit 0），5 种语言全部页面及英文深色/搜索/侧边子菜单组合图已重新输出。
- 预览工具 Info.plist 版本号更新为 1.2.0；源码与已发布 v1.2.0 标签一致（此后仅有发布脚本与文档提交）。
- 首页运行中应用区在本次渲染中显示 8 个本机应用（两行），侧边子菜单组合图同步更新。
- 这些仍是离屏原生渲染和样例状态，不是实机菜单栏截图，也不代表硬件行为验证。

## 2026-09-27：应用图标 v2（The Orb）与 20 秒介绍片

- 图标改用概念 A（`Design/AppIcon/concepts/A-orb.svg`）：三组 Icon Composer 图层 `01-orbit` / `02-status-dots` / `03-signal`，背景源色 `#2F63E8`。
- `Scripts/render-app-icon.sh` 经 Icon Composer `ictool` 渲染成功（exit 0），六种外观与 16–256 px 预览已更新；Debug 构建成功（exit 0），`Design/AppIcon/FuseBar.icns` 从新构建的应用包复制。
- 目视检查：默认、透明、染色外观保留轨道/数值弧与两亮两暗状态点的层次；深色外观由系统着色为单一蓝色，轨道与数值弧的明暗差减弱，属自动适配结果。
- 介绍片由 HyperFrames 0.8.78 渲染（1920×1080、30 fps、20 s、中英字幕、原创合成配乐），结尾卡使用上述 `ictool` 默认外观渲染图；README 使用其无声 WebP 预览，带声音的 MP4 作为 v1.2.0 release 附件 `FuseBar-intro-20s.mp4`。

## 2026-10-05：产品改进批次（P0–P2）

- 环境：macOS 26.7 (25G229)，Apple Silicon，Xcode 27.1。Debug 构建，测试在沙盒宿主应用内运行。未发布、未改版本号。
- 测试：`zsh Scripts/build.sh` 成功；`zsh Scripts/test.sh` 通过 76 项 XCTest 和 25 项 Swift Testing（基线为 64 + 25）。新增测试覆盖：搜索分级/别名/拼音、系统设置关键词；网格中当前应用移到末位；托管窗口中搜索框聚焦时 ⌘2 打开第二格（`performKeyEquivalent`）；回车执行最佳结果，声音输出结果打开声音子菜单；全新偏好下首次引导回车进入首页并聚焦搜索；电池估算的适用条件；Wi-Fi 路径不可用状态；诊断信息去标识；设置窗口 Esc/⌘W 关闭；项目打开方式的选项与旧数据兼容。
- 变异检查：分别去掉 ⌘ 数字快捷键、去掉搜索中的输出条目、恢复旧的「开始使用」逻辑，对应测试均失败，恢复后通过。旧逻辑下首次引导无法离开的问题由此复现并已修复。
- 搜索对比（与审视时的同一组样例比较）：`sa` 时 Safari 排第一（原为 Messages），`te` 时 Terminal 排第一（原为 Notes），`a` 命中 7/13（原为 13/13），`wx`/`weixin` 能找到微信（原为 0 条）。
- 离屏原生渲染（五种语言，输出到临时目录，未覆盖 `docs/previews`）：目视检查了引导页、项目编辑页（打开方式）、电池子菜单、设备搜索结果、设置窗口的布局。同时修复渲染脚本未编译 asset catalog、导致蓝牙标记空白的问题（1.2.1 起存在）。这些是示例状态的渲染，不是实机截图。
- 实际启动：Debug 构建（Apple Development 签名，Team N9Q47Y2LQ4，`codesign --verify --strict` 通过）作为第二个实例在后台运行 6 秒，无 error/fault 日志、无崩溃报告，之后正常退出。未替换 /Applications 中的 1.2.0。
- 搜索性能：用 400 条合成条目做 `-O` 基准，每次搜索约 2.4 ms（加入子串门槛前约 3.7 ms）；结果列表每次渲染只计算一次（原为 3 次）。
- 编译警告：只有既有的 2 条（FileShortcuts.swift:25、InputSources.swift:58），没有新增。
- 尚未验证（需要实机操作）：真实 NSPopover 中的 ⌘1–⌘9 与搜索回车；从状态栏打开设置窗口时的激活与焦点归还；通过搜索切换音频输出、连接蓝牙的硬件结果；用指定应用打开项目目录（沙盒书签 + NSWorkspace）；真实网络中的「已连接但网络不可用」状态；电池供电时的剩余时间显示；全新偏好下首次引导的真实流程；macOS 14/15、Intel 机型，以及全屏/多显示器下的快捷键唤出。

## 2026-10-05：1.3.0 (6) GitHub 发布

- 流程：功能提交 522317d、发布提交 77af094 推送后，运行 `zsh Scripts/release.sh v1.3.0`。脚本内测试通过（76 项 XCTest + 25 项 Swift Testing），Release 归档成功，公证上传成功，第二次轮询时导出带票据的应用。`prepare-release.sh` 本地校验：codesign 严格校验与 Designated Requirement 通过，`stapler validate` 通过，`spctl` 结果为 Notarized Developer ID。之后推送 tag v1.3.0，并创建草稿 release。
- GitHub Action「Verify and publish release」（run 37220142523）成功：校验草稿并下载资产，校验签名、公证、版本、架构和五种语言资源后发布。发布时间 2026-10-05 01:20（+0800），标记为 Latest。资产为 `FuseBar-1.3.0-macOS.zip`（3,016,297 字节）和 `SHA256SUMS.txt`。
- 独立复核：从 GitHub 下载的 ZIP，SHA-256 为 `201c4e363be5577658fd76365922d78ac3564d1e21d6470f18fb6c1bdbf93258`，与 SHA256SUMS.txt 及本地构建一致。解包后 codesign 严格校验、Developer ID（Team N9Q47Y2LQ4）要求、stapler、spctl（Notarized Developer ID）均通过；架构为 x86_64 + arm64；bundle ID `com.clothpath.fusebar`，版本 1.3.0 (6)；entitlements 与之前相同。
- 发布出来的二进制在沙盒中后台运行 6 秒，无 error/fault 日志、无崩溃报告，之后正常退出。本机 /Applications 中仍为 1.2.0，未替换。
- App Store 按维护者决定不发布（见 PLAN）。上一条列出的实机操作项，以及 macOS 14/15、Intel 机型，仍未验证。

## 2026-10-05：搜索结果的方向键与回车（中文输入法）

- 用户反馈：搜索结果出现后，↑↓ 不切换选中项，回车不打开。
- 根因：当前输入源是微信输入法（`com.tencent.inputmethod.wetype.pinyin`）。组字时 ↑↓ 和回车被输入法候选窗消费，SwiftUI 的 `onKeyPress`/`onSubmit` 收不到。直接把按键派发给托管窗口时功能正常（新增测试证实），所以问题只出在输入法组字这条路径上。
- 修复：AppDelegate 已有的本地按键监视器在事件派发给字段编辑器（也就是交给输入法）之前，接管主面板搜索框的 ↑/↓/回车/小键盘 Enter。只在有搜索结果时消费；没有结果时仍交给输入法。带 ⌘⌃⌥⇧ 的组合键和其他窗口的按键都不接管。
- 验证：79 项 XCTest + 25 项 Swift Testing 通过。新增测试覆盖按键映射、AppDelegate 路由（↓ 再回车打开第二项）、托管窗口中的方向键选择。去掉处理器注册后路由测试失败（变异检查）。第三方输入法在测试中无法确定性地驱动，真实组字下的行为需要装上新版后实机确认。

## 2026-10-05：1.3.1 (7) GitHub 发布与本机安装

- 修复提交 5e75b4a、发布提交 449e658 推送后，运行 `zsh Scripts/release.sh v1.3.1`：脚本内测试通过，归档成功，公证在第二次轮询时完成；本地校验 codesign/DR、stapler、spctl（Notarized Developer ID）均通过。推送 tag v1.3.1 并创建草稿。
- GitHub Action（run 37223418842）全部步骤成功，2026-10-05 02:11（+0800）发布为 Latest。资产为 `FuseBar-1.3.1-macOS.zip`（3,020,544 字节）和 `SHA256SUMS.txt`；下载后的校验和与 SHA256SUMS.txt 及本地构建一致（`7cb52bb803a8de36…`）。
- 本机安装：退出正在运行的 1.3.0，旧版移到废纸篓（“FuseBar 1.3.0.app”），从发布 ZIP 解压到 /Applications。安装后的应用版本为 1.3.1 (7)，Developer ID（Team N9Q47Y2LQ4）签名，stapler 与 spctl 均通过，架构为 x86_64 + arm64。启动后无 error/fault 日志、无崩溃报告。
- 待实机确认：在微信输入法组字状态下，搜索结果里的 ↑↓ 切换和回车打开。

## 2026-10-05：搜索框组字态吞掉首次点击（点击切换输入源无效果）

- 用户反馈：正在输入框里打字时，点击切换输入源无效果，需要重开面板再点选一次；焦点不在输入框时切换正常。
- 排查：用 CGEvent 合成鼠标事件驱动真实 Release 构建逐步复现。与目标 app 无关（TextEdit/ZCode 真实 app + 组合态实测切换均成功）；也排除了 TISSelectInputSource 读回滞后（0ms 读回即新值、2.5s 内不回切）与激活时恢复 per-app 输入法（本机 `TextInputGlobalPropertyPerContextInput = 0`，TextEdit 真实打字建立记忆后重激活不回切）。真正的路径在面板自身：面板每次打开自动聚焦搜索框（`PopoverView.onAppear`），拼音组字时 AppKit 把面板内第一次点击用于提交组字文本，行不触发，且提交的查询把状态行替换为搜索结果——复现截图显示二级菜单未打开、查询变成 "ni"、状态行消失、无任何切换。
- 修复：AppDelegate 已有的本地鼠标监视器在事件派发前检测面板窗口的 field editor 组合态（`hasMarkedText`），点击落在输入框之外（含侧边子菜单窗口）时丢弃组合（`NSTextInputContext.discardMarkedText`，无活动输入会话时回退为直接清空 marked range），布局保持稳定，首次点击直接命中行。点击回到输入框本身时保留组合。核心逻辑提取为 `discardActiveComposition(in:clickLocation:)` 静态方法。
- 测试：`zsh Scripts/build.sh` 成功；`zsh Scripts/test.sh` 82 项 XCTest（基线 79）+ 25 项 Swift Testing 全部通过。新增 3 项：面板内行点击丢弃组合且不产生查询、无面板窗口时不动、点击输入框本身保留组合。测试用例借助现有引导-回车路径让 field editor 在无头环境中真实落位（popover 窗口在测试 runner 中无法成为 key）。
- 实机验证：Debug 构建 + 合成鼠标事件驱动真实 app：状态项打开面板 → 真实键码注入 "ni" 组合态（候选窗出现）→ 首次点击 Input source 行即打开二级菜单（修复前同路径菜单不打开且查询被污染），随后点选 ABC 实际切换，TIS 读回 `com.apple.keylayout.ABC` 并保持，面板按设计关闭。此为合成事件驱动的实机操作验证，非模拟截图。
- 环境恢复：插桩代码已还原，临时注册的 ⌃⌥S 快捷键已删除，验证后 /Applications 中的 Release 1.3.1 已重启，输入源恢复为微信输入法。
- 未验证：中文（拼拼）以外的第三方输入法（如搜狗）组字态下的同一交互；VoiceOver 下的组合态提示。

## 2026-10-05：1.3.2 (8) GitHub 发布与本机安装

- 修复提交 0f25805、发布提交 212eba2 推送后，运行 `zsh Scripts/release.sh v1.3.2`：脚本内测试通过（82 项 XCTest + 25 项 Swift Testing），归档成功，公证第一次轮询即完成，导出的 app 校验 codesign/DR、stapler、spctl（Notarized Developer ID）均通过，`prepare-release.sh` 生成 `FuseBar-1.3.2-macOS.zip`。推送 tag v1.3.2 并创建草稿。
- GitHub Action「Verify and publish release」（run 37302989398）22 秒成功：校验草稿、签名、公证、版本与架构后发布。2026-10-05 19:27（+0800）发布为 Latest，资产为 `FuseBar-1.3.2-macOS.zip`（3,022,083 字节）和 `SHA256SUMS.txt`，发布说明取自 RELEASE_NOTES.md。
- 本机安装：退出正在运行的 1.3.1，旧版移到废纸篓（"FuseBar 1.3.1.app"），把发布流水线导出的公证版拷贝到 /Applications。安装后版本为 1.3.2 (8)，Developer ID（Team N9Q47Y2LQ4），spctl 通过。启动后无 error/fault 日志，状态项无障碍描述正常。

## 2026-10-07：README 介绍片预览换成 v2

- 来源：用户从 HyperFrames 导出的 `fusebar-20s-v2_2026-10-06_15-24-31.webp`（1920×1080，600 帧，30 fps，20 s，16,308,166 字节）。面板是 1.3.2 源码的离屏渲染（示例数据），不是实机录屏。
- 压缩：隔帧取 300 帧，Lanczos 缩到 800×450，`img2webp -kmax 1 -sharp_yuv -lossy -q 70 -m 6`，帧时长按 67/66/67 ms 循环，总长 20.000 s，无限循环。两帧相同被合并，共 298 帧，2,534,760 字节，覆盖 `docs/previews/fusebar-intro.webp`。
- 检查：用 img2webp 默认关键帧设置时，编码器把与上一帧相近的 8×8 块直接沿用上一帧，渐变背景出现明显色块。改为每帧都是关键帧（与旧预览一样，每帧都是完整画面）后，放大 2 倍与源帧对比 2 帧，另抽 6 帧原尺寸查看：渐变无色块，字幕、面板和代码文字清晰。
- README 去掉 “silent preview” 和 v1.2.0 MP4 链接，说明改为 1.3.2 面板渲染。本地 8 个 mp4（`build/` 与 `videos/` 下，均未纳入 git）、v2 渲染的 meta.json 和 16 MB 原始 webp 已移到废纸篓。GitHub release 上的 mp4 附件未动。

## 2026-10-07：README 精简与中文版

- README 改为“下载 → 功能 → 截图 → 隐私 → 限制 → 构建”的顺序，功能合并为 8 条，删去与功能列表重复的使用说明和面向维护者的提示；下载链接改为 releases/latest，不再写死版本号。
- 新增 `README.zh-Hans.md`，与英文版逐节对应，界面用词取自应用的 zh-Hans 文案，截图用现有 zh-Hans 渲染图。侧边子菜单组合图、搜索和深色外观只有英文渲染，中文版没有放。
- 两份 README 的本地链接和图片路径全部存在（英文 20 个，中文 19 个）。

## 2026-10-11：外环顶部电量数字与低电红色图标

- 测试：`zsh Scripts/test.sh` 通过，83 项 XCTest + 26 项 Swift Testing。新增或改写：顶部数字的显示与隐藏条件、底部只保留音量数字、旧 `batteryLevel` 存储值的回落、低电红色条件（19%/7% 变红；20%、接电源、关闭电池指标、未知、无电池不变红）、开口圆环左右半段的角度分配、偏好持久化。
- 离屏渲染（模拟状态）：22 pt 的 @2x/@1x 像素级放大、20 pt 面板和 66 pt 图谱，覆盖 76/100/48/19/7%、充电、未知，以及关闭数字、底部音量数字、声音中心三种设置。测量 SF 数字墨迹后选定 condensed 6 pt（“100” 用 compressed 5 pt）和 40° 半缺口；标准宽度的 “100” 会压到弧线端点。@1x 下数字只有约 4 px 高，可辨识度有限。
- 实机菜单栏（本机 macOS 26.7）：电量读数由只存在于临时构建中的环境变量覆盖（未提交，源码已还原），与已安装的 1.3.2 并排运行并截取菜单栏。76%：单色模板，顶部显示 “76”，左半段满、右半段部分填充。15%：整个图标为红色，底部感叹号。7%：圆环、右侧电池符号和 “7%” 文字均为红色。电量是模拟值，不是实际低电；真实放电到 20% 以下、接拔电源时的切换，以及 macOS 14/15 尚未验证。
- `NSStatusBarButton.contentTintColor`：独立的临时状态项没有出现在本机菜单栏，AppKit 缓存绘制显示为黑色，无法确认效果，因此没有采用。
- 本机安装：Release 归档用 `Distribution/DeveloperID.plist` 导出（Developer ID 签名，未公证），满足已安装 1.3.2 的指定要求（反例团队要求校验失败），TCC 权限和沙盒容器因此沿用。退出运行中的 1.3.2，旧版移到废纸篓（“FuseBar 1.3.2.app”），新版拷贝到 /Applications 后启动。版本号未改，仍为 1.3.2 (8)。spctl 报告 “Unnotarized Developer ID”；本机构建没有隔离属性，可以正常运行。启动后两分钟内没有 error/fault 日志。菜单栏实测显示 “57”，与 `pmset` 读数 57% 一致，左半段满，右半段顶部少量填充。

## 2026-10-11：1.4.0 (9) GitHub 发布与本机安装

- 功能提交 d6e2b97 和发布提交 527d644（版本号、发布说明、README、29 张重新渲染的预览图）推送后，运行 `zsh Scripts/release.sh v1.4.0`：脚本内测试通过（83 项 XCTest + 26 项 Swift Testing），归档成功，公证在第二次轮询时完成，`prepare-release.sh` 校验后生成 `FuseBar-1.4.0-macOS.zip`。推送 tag v1.4.0 并创建草稿。
- GitHub Action「Verify and publish release」（run 38134392136）的 publish 作业 16 秒成功：校验草稿、签名、公证、版本与架构后发布。2026-10-11 19:07（+0800）发布为 Latest，资产为 `FuseBar-1.4.0-macOS.zip`（3,025,697 字节）和 `SHA256SUMS.txt`；下载的校验和与本地 ZIP 一致（149c7d5d…）。
- 本机安装：解压发布的 ZIP，确认版本 1.4.0 (9)，codesign 严格校验、stapler、spctl（Notarized Developer ID）和 arm64 + x86_64 架构均通过。退出正在运行的本地开发构建，将其移到废纸篓（“FuseBar local build.app”），把发布版拷贝到 /Applications 后启动。启动后没有 error/fault 日志。当时已接电源，电量 51%，正在充电。菜单栏实测：顶部显示 “51”，左半段满，右半段刚开始填充，底部显示充电闪电，电量数字和充电状态同时可见。


## 2026-11-01：运行时、展示与操作优化（开发中，未发布）

- 基线：对本批修改前的 HEAD 使用本地 ad-hoc 签名构建、测试，通过 83 项 XCTest + 26 项 Swift Testing。标准 `zsh Scripts/build.sh` 在基线与本批代码上最初均报告找不到 Team `N9Q47Y2LQ4` 的 Mac Development 签名身份。后续定位发现用户钥匙串搜索列表为空；显式检查 login.keychain-db 可见有效 Apple Development 和 Developer ID Application 身份及私钥。维护者已恢复 login 钥匙串搜索列表；先前失败属于签名身份可见性问题，并非私钥实际缺失，后续签名构建结果另行记录。
- 本批本地 ad-hoc 构建通过；观察到既有 `FileShortcuts.swift:25` actor 隔离警告与 `InputSources.swift:58` 的 `iconRef` 弃用警告。本地构建不等于 Developer ID、公证或商店归档验证。
- 最终完整测试：`XCODE_XCCONFIG_FILE=/tmp/fusebar-verification.xcconfig zsh Scripts/test.sh` 通过，94 项 XCTest + 28 项 Swift Testing，共 122 项，零失败（基线 109 项）。xcconfig 仅为本地验证覆盖 `CODE_SIGN_IDENTITY=-`、`CODE_SIGN_STYLE=Manual`；日志 `/tmp/fusebar-test-complete.log`。新增验证涉及调度领域/回退、声音列表读取与写入隔离及旧结果保护、应用目录刷新/激活、退出确认、类别搜索、视觉依赖与等价视图像素、诊断错误去标识。
- 首次完整测试发现新增强制退出警告的取消默认按钮断言失败；已显式设置原生默认按钮为取消，并移除与 AppKit 自动改写 keyEquivalent 冲突的断言。最终测试确认取消是默认按钮、强制退出无快捷键、取消回调不执行退出。无界面测试环境未能建立用于合成事件的 key window，Return/Escape 实际按键投递仍未验证，不据此增加事件监视器。
- Release `-O` 独立性能测试使用 `/tmp/fusebar-release-verification`，仅命令行覆盖 `ENABLE_TESTABILITY=YES`、`ENABLE_HARDENED_RUNTIME=NO` 和 ad-hoc 签名，未改工程发布配置。1000 个合成 ASCII 条目、7 个查询：首次总计约 29.14 ms；10 次暖批次平均约 32 ms（约 4.6 ms/查询），相对标准差约 24%，首个测量批次 54.5 ms、其余约 28–29.6 ms。测试与 Debug 全套测试重叠运行，因此仅为近似成本，不是前后优化对比；不包含条目构造、UI、拼音或硬件成本。本批未新增搜索归一化/拼音缓存。
- 三秒回退计时器及其唤醒频率保留；减少的是大部分 tick 的电池/声音领域读取，未声称减少定时唤醒。测试覆盖回退领域选择、通知源不可用时的电池回退，以及声音列表读取与切换结果竞争；IOPS 事件投递和休眠唤醒仍待实机验证。
- `Scripts/render-readme-previews.sh /tmp/fusebar-optimization-previews` 成功生成五语预览，目视检查简体中文状态页、英文搜索页、法文声音页，布局未见异常裁切或重叠（应用长名称仍按设计截断）。这些是离屏示例状态，未覆盖真实硬件连接或屏幕菜单栏；未替换已发布截图。
- 本批没有能耗、CPU、长时间运行或真机设备切换测量，不推导省电幅度。@1x 圆环数字仍沿用 2026-10-11 的离屏结论（约 4 px 高，可辨识度有限）；未新增 @1x/@2x 实机、全屏菜单栏、VoiceOver、睡眠唤醒、真实蓝牙/声音路由和跨 macOS 版本验证；按住 ⌘ 的序号展示与输入法组合态下的修饰键兼容也需现场交互验证。
- 版本号未改，未安装、提交、推送或发布；用户草稿 `docs/TRIGGERS_PLAN.md` 与未跟踪商店元数据保持原样。


### 1.5.0 (11) 发布准备与预览刷新

- `project.yml` 版本更新为 1.5.0 (11)，`xcodegen generate` 成功；发布说明和中英文 README 同步本批行为。签名配置未改。
- `zsh Scripts/render-readme-previews.sh docs/previews` 成功，用 1.5.0 源码生成五种语言的静态预览；目视检查简体中文状态页、英文搜索页，⌘1–9 提示及声音/蓝牙类别可见，未见异常重叠，长名称按设计截断。仅保留本批实际变化的状态/编码/搜索/侧边组合图；未变的设备/引导/输入源/设置/项目预览恢复原文件，避免无关重绘噪声。不作为实际窗口显示验证。介绍片保持 1.3.2 素材，预览索引单独注明。
- 恢复 login 钥匙串搜索列表后，标准 `Scripts/build.sh` 成功，签名身份 Apple Development、Team `N9Q47Y2LQ4`，严格 codesign 验证通过；该次构建在版本更新前启动，产物仍是 1.4.1。随后 1.5.0 标准签名 `zsh Scripts/test.sh` 通过，94 项 XCTest + 28 项 Swift Testing，共 122 项，未使用签名覆盖；日志 `/tmp/fusebar-release-signed-test.log`。最终标准 `zsh Scripts/build.sh` 亦通过，Info.plist 核对为 1.5.0 (11)，严格 codesign 校验通过；日志 `/tmp/fusebar-release-signed-build-final.log`。Developer ID 导出、公证和 GitHub 发布流水线结果另行记录。


## 2026-11-01：1.5.0 (11) GitHub 发布

- 发布提交 `cbdbd29bce607bbb5d3064a7e0b5504addeb4d86` 推送后，从独立干净 worktree `/tmp/fusebar-release-v1.5.0` 运行既有 `zsh Scripts/release.sh v1.5.0`；原工作区两份未跟踪草稿保持原样。脚本内标准签名测试通过（94 项 XCTest + 28 项 Swift Testing，共 122 项），通用架构归档成功，公证导出在第二次轮询完成；完成打包后，脚本创建并推送 tag `v1.5.0`。
- `prepare-release.sh` 严格 codesign、Developer ID Team `N9Q47Y2LQ4`、stapler 和 spctl（Notarized Developer ID）校验通过。生成 `FuseBar-1.5.0-macOS.zip`，3,051,506 字节，SHA-256 为 `4621f17c51f9063c8b1cf586b49575d2aab73956db7153b34568b36a781a906c`。
- GitHub「Verify and publish release」run `41225529427` 首次在 stapler 访问 Apple CloudKit 时遇到 `NSURLError -1005`（连接丢失）；同一个 ZIP 未改动，重试 attempt 2 用时 13 秒成功，通过独立校验后于 2026-11-01 01:39:47（Asia/Singapore）[公开发布 1.5.0](https://github.com/huanglizhuo/FuseBar/releases/tag/v1.5.0)。
- 从 GitHub 下载公开资产后，重新核对版本 1.5.0 (11)、x86_64 + arm64、严格签名/指定要求、stapler 和 spctl 均通过。下载公开 `SHA256SUMS.txt` 与 ZIP 后，逐项比较返回 `./FuseBar-1.5.0-macOS.zip: OK`。GitHub `releases/latest` API 确认 `v1.5.0`，`draft=false`、`prerelease=false`。
- 未安装到本机 `/Applications`，未提交 App Store。签名和公证不替代前述真实设备路由、休眠唤醒、低分辨率菜单栏、VoiceOver 与按键投递等待验证项；本次不新增硬件或能耗覆盖声明。


### 2026-11-01：1.5.0 (11) 本机替换安装

- 按维护者要求，于约 01:58:37（Asia/Singapore）将公开发布 ZIP 中的 1.5.0 (11) 安装到 `/Applications/FuseBar.app`。替换前暂存副本通过严格/深度签名、旧版指定要求兼容性、Team `N9Q47Y2LQ4`、stapler 与 spctl 校验。旧版 1.4.0 (9) 完整移到 `/Users/lizhuo/.Trash/FuseBar-1.4.0-backup-cadc42e32f.app`。
- 确认旧进程 PID 15495 的应用路径后以 SIGTERM 退出；从准确安装路径启动新版，PID 45807，独立确认持续存活超过 20 秒，版本 1.5.0 (11)。安装后 codesign、Developer ID 指定要求、stapler、spctl（Notarized Developer ID）均通过。未修改偏好、TCC 授权或沙盒数据。
- 启动统一日志包含 CFBundle `AddInstanceForFactory`、CoreAudio `1852797029` 与 CoreBluetooth `No name or address` 错误，不能称零错误启动。尚无测量证据判断其硬件影响；未执行真实连接、音量或界面交互测试，前述硬件验证限制继续适用。


## 2026-11-08：Issue #2 Wi-Fi 关闭确认留在子菜单内

- 将 Wi-Fi 的 SwiftUI `confirmationDialog` 替换为同一子菜单内的说明、取消与关闭按钮，避免确认按钮属于额外窗口而被外部点击逻辑提前关闭。确认期间收起网络选择列表并清理密码输入；取消、面板消失或电源不再开启时清理确认状态。重复确认有状态与 busy 守卫，真实写入仍使用原有 CoreWLAN 后台调用、回读和失败反馈。
- Escape 先交给当前子菜单的原生快捷键处理；确认可取消时只取消，再按一次才按原顺序关闭子菜单。没有扩大外部点击豁免范围，也没有改变文件选择器和其他系统弹窗策略。
- 回归先在原实现挂载真实 WiFiPanel，成功操作开关后无法在同一子菜单找到取消按钮，测试失败（`/tmp/fusebar-issue2-red.log`）。修复后的 `SideSubmenuTests.testWiFiConfirmationCancelEscapeReopenAndRetryStayInsideSubmenu` 通过进程内辅助功能操作真实 SwiftUI 控件，覆盖确认/取消按钮的窗口归属、取消无写入、两次 Escape、外部关闭后重开、重复确认只写入一次、模拟写入失败后重试成功。硬件写入使用可注入的假写入器，未关闭本机 Wi-Fi。
- 本机 macOS 26.7：`zsh Scripts/test.sh` 通过，95 项 XCTest + 28 项 Swift Testing，共 123 项，零失败；日志 `/tmp/fusebar-issue2-tests.log`。`zsh Scripts/build.sh` 通过，日志 `/tmp/fusebar-issue2-build.log`。`git diff --check` 通过。无新源码文件、工程配置或运行依赖，无需重新生成工程。
- 此次测试使用模拟的子菜单展示生命周期、真实 SwiftUI 控件及合成 Escape；不等同于真实菜单栏鼠标/键盘投递、VoiceOver 操作或硬件断网验证。macOS 15.8.1 / M1 的用户原环境仍待验证。未安装到 `/Applications`、发布或修改版本号；Issue #1 未处理。保留本次开始前已有的验证记录和未跟踪草稿。

### 1.5.1 (12) 发布准备

- `project.yml` 与生成的 Xcode 工程更新为 1.5.1 (12)，发布说明聚焦 Issue #2；未扩大产品范围或改变签名配置。
- 版本更新后标准 `zsh Scripts/build.sh`、`zsh Scripts/test.sh` 均通过（95 项 XCTest + 28 项 Swift Testing，共 123 项，零失败），日志分别为 `/tmp/fusebar-1.5.1-build.log`、`/tmp/fusebar-1.5.1-tests.log`。构建产物 Info.plist 确认为 1.5.1 (12)。签名公证及 GitHub 公开发布结果另行记录。


### 1.5.1 (12) 已在 GitHub 发布

- 发布提交 `c166e21` 推送到 `main` 后，从独立干净工作区 `/tmp/fusebar-release-v1.5.1` 运行 `zsh Scripts/release.sh v1.5.1`。脚本内 123 项测试、Release 通用架构归档、Developer ID 签名、公证上传、已公证应用导出及本地校验通过；公证在第二次轮询完成。导出构建号为 12，架构为 x86_64 + arm64。
- `gh release create` 遇到账号 GraphQL 配额限制，脚本在推送 tag 后停止。使用 GitHub REST API 创建同一 tag 的草稿并上传原 ZIP，未重新打包或跳过校验。ZIP 大小 3,054,801 字节，SHA-256 为 `81afa3f7e6c468b58ecf834476ecdf58a2f9de086b4a5b55b326a5ce3d6721f4`；公开资产的 GitHub digest 与本地一致。
- GitHub「Verify and publish release」run `42474853022` 首次在访问 Apple 公证票据服务时发生 `NSURLError -1005` 网络断连；重跑同一 job 后所有检查通过，并于 2026-11-08 19:16:27（Asia/Singapore）公开发布 [1.5.1](https://github.com/huanglizhuo/FuseBar/releases/tag/v1.5.1)，附签名 ZIP 和 `SHA256SUMS.txt`。API 确认 `draft=false`。
- 按维护者要求，在 [Issue #2 评论](https://github.com/huanglizhuo/FuseBar/issues/2#issuecomment-6720810193) 中 @SwanTane，附新版下载链接并请其在 M1 / macOS 15.8.1 上验证确认、取消和重新打开操作。Issue 保持打开等待反馈；Issue #1 未处理。连接器缺少重跑与评论权限，相关操作使用本机 GitHub CLI 的 REST 接口完成。
- 本次未替换 `/Applications/FuseBar.app`，未提交 App Store；真实断网及反馈者环境的交互验证仍待完成。发布前已有的本机安装记录和两份未跟踪草稿保持原样。

### 2026-12-07 生产代码精简验证

- 以提交 `00094a0` 为基线，按 `wc -l Sources/FuseBar/*.swift` 统计，5,444 行降至 5,394 行，净减 50 行（0.92%）。测试、资源和工程文件均在该口径之外。50% 的目标尚未达到。
- 改动前后各运行 `zsh Scripts/test.sh`，95 项 XCTest 和 28 项 Swift Testing 均通过。最终工作区的 `zsh Scripts/build.sh` 通过。
- 分别构建基线与工作区，并以 `--render-gallery` 导出模拟图。浅色圆环图谱、深色圆环图谱及界面预览三对 PNG 的 SHA-256 分别一致。
- 用 `swiftc -O` 单独编译两版 ApplicationShelfModel。输入 100 个运行中的应用、倒序最近使用列表，轮换前台应用，每组调用 home 10,000 次。8 轮交替测试的中位耗时由 305.3 ms 降至 248.1 ms，每组校验和均为 179000。此项测量覆盖应用架排序，整机 CPU、内存、能耗及外接设备实测仍待验证。

### 2026-12-07 隐式不变量审计

- [审计报告与复核命令](audits/INVARIANTS.md) 对当前生产代码列出 40 条有前提的契约及 25 个反例。独立 Swift 探针复现 C1–C12，额外的截图入口类型检查复现 C13。
- 音量写入控制模型穷尽 7 个可达状态、20 条转移；回退轮询穷举 20 个输入组合。标准构建与 123 项测试通过。音频/Wi-Fi 写入见证使用注入替身。

### 2026-12-20 保持唤醒：合盖运行已放弃

- V7：沙盒主 app 通过 `SMAppService.daemon` 注册 helper 被 BTM 拒绝，合盖运行功能因此放弃并删除（helper、mach-lookup 例外、合盖/电池确认逻辑）。保留沙盒。
- 2026-12-20 按维护者要求，预设精简为 关闭 / 不限时 / 1 小时 / 5 小时 / 直到…，并删除电池 20% 自动停止；下方 15/2 小时与电量停止的描述已作废。
- 保持唤醒现仅阻止空闲睡眠。面板为单一列表（关闭 / 不限时 / 15 分钟 / 1 小时 / 2 小时 / 5 小时 / 直到…）；运行中的行显示剩余时间与结束时刻。
- 侧边子菜单改为由 `NSHostingController.sizingOptions` 的 `.preferredContentSize` 驱动 popover 尺寸；离屏渲染（NSHostingView，宽 300，深色）确认各状态内容完整，包括“直到…”的时间输入框。这是模拟渲染，不是实机截图。
- 以下项目**未在真机上验证**：空闲睡眠断言在锁屏/熄屏下是否阻止系统睡眠；热保护停止；`open "fusebar://awake/stop"`；真实应用里侧边 popover 在内容变化时的尺寸跟随。

### 2026-12-20 保持唤醒改为 Caffeine 行为（屏幕常亮）

- 用户反馈“保持唤醒不工作”。`pmset -g assertions` 显示 FuseBar 的 `PreventUserIdleSystemSleep` 已持有 1 小时 43 分，断言本身有效；实际现象是只防系统睡眠，屏幕照常熄灭并锁屏。
- 断言改为 `kIOPMAssertionTypePreventUserIdleDisplaySleep`（等价 `caffeinate -d`），不提供开关；面板标注改为 `caffeinate -d`。build 与 test 通过。
- 已观察（本机，安装到 /Applications 后重启）：上次会话自动恢复，`pmset -g assertions` 列出 `pid FuseBar PreventUserIdleDisplaySleep named: "FuseBar keep awake"`。尚未在真机上观察屏幕超过显示器睡眠时间仍保持常亮，也未验证屏保是否被阻止。

## 2026-12-20 运行应用网格连续切换（待真机验证）

⌘1–9 或点击网格图标切换应用后菜单保持打开；弹窗展示期间临时注册全局热键 ⌘1–9，FuseBar 非活动时另注册 Esc。

已观察（macOS 26.6，临时脚本，非 FuseBar 构建）：`.applicationDefined` 的 NSPopover 在其他应用成为前台后仍可见（`hidesOnDeactivate` 为 false，窗口在屏幕上）；Carbon 注册 ⌘1–9 与 Esc 返回 noErr；非活动进程调用 `NSRunningApplication.activate(options: [])` 能把 Finder 切到前台。单元测试 113 项通过（含失活判定与热键 ID → 槽位映射）。

| 项 | 内容 | 状态 |
|---|---|---|
| C1 | 切换到其他应用后按 ⌘1–9，热键是否触发并继续切换（焦点在目标应用中） | 待真机验证 |
| C2 | 点击图标连续切换（FuseBar 非活动时第一次点击是否直接生效） | 待真机验证 |
| C3 | 目标应用在前台时按 Esc 关闭菜单；FuseBar 活动时 Esc 仍走本地逻辑（先关子菜单） | 待真机验证 |
| C4 | 点击目标应用窗口、点击状态按钮、打开设置仍关闭菜单；关闭后 ⌘1–9 / Esc 在其他应用中恢复原样 | 待真机验证 |
| C5 | 目标应用已隐藏/最小化/无窗口时切换是否可见（`activate` 加 `openApplication`） | 待真机验证 |
| C6 | 其他应用已占用 ⌘数字热键时的表现（注册失败则回退为菜单内 ⌘N） | 待真机验证 |

## 2026-12-24 低电量红色电池警示图标（默认开启）

- 新增 `IndicatorPreferences.lowBatteryIcon`（持久化键 `lowBatteryIcon`，默认 true）与设置项「低电量显示红色电池和感叹号」，关闭电池外环时该开关禁用。未接电源且电量低于 20%（沿用 `battery.low`）时，菜单栏图标替换为 32×22 pt 非模板图：红色 `battery.0percent` / `battery.25percent` 加红色 `exclamationmark`；不再叠加严重低电百分比文字，输入法图标不抢占。关闭选项后恢复原红圆环及 <10% 的百分比后缀；电量回到 20% 或接上电源恢复普通圆环，长度回到 28 pt。
- `zsh Scripts/build.sh` 通过；`zsh Scripts/test.sh` 通过（108 项 XCTest + 29 项 Swift Testing，共 137 项，零失败），日志 `/tmp/fusebar-lowbattery-build.log`、`/tmp/fusebar-lowbattery-tests.log`。`git diff --check` 通过。未新增源文件或依赖，无需重新生成 Xcode 工程。
- 离屏渲染 `LowBatteryMenuIcon`（4 倍，浅/深背景，10% 与 19% 电池档位）确认仅显示红色电池与感叹号、无其他圆环或文字残留（模拟渲染 `/tmp/lowbattery-preview.png`，非真机菜单栏截图）；像素测试确认非模板且含不透明红色像素。未在真实菜单栏低电量硬件状态下观察切换，未安装到 `/Applications`、未发布。
- 本机更新（2026-12-24）：代码与测试提交推送到 `origin/main`（未升版本号、未创建公开 release tag）。用 `xcodebuild archive` + `Distribution/DeveloperID.plist` 导出 Release 通用架构（arm64 + x86_64）构建；导出的 designated requirement 与原 `/Applications` 安装完全一致，Developer ID Team `N9Q47Y2LQ4`，严格签名验证通过。旧版 1.6.1 (14) 备份至 `/tmp/FuseBar-before-lowbattery-icon.Pm8AE3/FuseBar.app`，新包经 `ditto` 安装到 `/Applications/FuseBar.app`，安装后 `codesign --verify --deep --strict` 通过；`open` 重启后确认进程（PID 78940）从 `/Applications/FuseBar.app/Contents/MacOS/FuseBar` 运行，用户偏好未重置。

### 2026-12-24 低电量警示改为百分比数字（按反馈修正）

- 用户反馈「需要显示剩余电量数字+感叹号，不是电池框的 icon」。`LowBatteryMenuIcon` 改为单个 `Text("\(level)%!")`（12.5pt bold、monospacedDigit、红色、38×22 pt 固定宽度），不再绘制电池框；触发条件、默认开启与持久化键 `lowBatteryIcon` 不变。5 种语言设置文案同步改为「红色电量数字/百分比和感叹号」。首次预览发现 34pt 宽截断为 `1…`，改为单 Text + 38pt 宽后离屏预览确认 `19%!`、`10%!`、`9%!`、`3%!` 在浅/深背景下完整无截断（`/tmp/lowbattery-num-preview.png`，模拟渲染非真机菜单栏截图）。
- `zsh Scripts/test.sh` 通过（108 项 XCTest + 29 项 Swift Testing，零失败，日志 `/tmp/fusebar-lowbattery-num-tests.log`）；Release 通用架构 Developer ID 归档导出通过，严格签名与 designated requirement 校验通过。替换 `/Applications/FuseBar.app` 并重启后进程从该路径运行（PID 81365），二进制 SHA-256 与导出包一致，旧包备份至 `/tmp/FuseBar-before-lowbattery-num.uoEq6q/FuseBar.app`。


## 2026-12-25 — UI/UX 全面 review 与截图刷新验收

- 依据 `ui-ux-pro-max` skill 的优先级（可访问性 → 交互 → 布局 → 风格一致 → 字体色彩 → 表单反馈）审查。skill 数据库对 `macOS menu bar control center compact utility --stack swiftui` 首次返回 0 条匹配，按规则改用更宽的 `button controls --stack swiftui`（命中 3 条 SwiftUI 可访问性/语义控件/Form 指南），并查询 ux 域的 focus、label、contrast、compact label overflow、form input label 结果；菜单栏特有的视觉判断以 macOS 原生 HIG 惯例和真实视图渲染回退（非 skill 数据库专有匹配）。另加载阅读了 `references/pro-rules.md` 与 `references/quick-reference.md` §1–§3。
- P0 修复：`StatusIcon` 的 `size` 对 SF Symbol 真正生效；首页声音改标准状态行 + 独立滑杆/百分比，去掉 `MacBo...speakers` 式中间截断；声音子菜单已选蓝牙输出优先显示勾选（不再显示“连接”），子菜单重复错误提示去重；搜索结果分类单行不折行、标题尾截断、VoiceOver label 带动作分类、空结果不再显示误导性键盘提示并补建议文案；设置去默认 TabView 改顶部 segmented + grouped Form/switch 并改可缩放窗口，项目编辑补可见 label、选中态、不预禁用保存 + 内联校验错误 + 已保存反馈；修复商店截图脚本引用已删除页面的 C13 编译错误并新增 `.sh` 包装，替换 1.0 遗留 `docs/store-screenshots` 和错误的“Current interface: 简体中文”文案。
- P1 修复：统一六个子菜单 `SystemMenuHeader`/`Footer`，设备图标去实心大蓝圆改浅底语义色，蓝牙动作改整行按钮内的动作胶囊，`StatusIcon` 统一尺寸字重，chevron 改 `chevron.right`，选中态与自绘键盘焦点环区分（保留根 `.focusEffectDisabled()` 消除已验证的 AppKit 横带伪影），搜索框加放大镜/清除键与焦点描边，引导与文件页改单一返回导航条并压缩引导高度与分节卡片，编码页状态按钮等宽与项目按钮等宽，文件页空态不再固定 280pt 大框，保持唤醒 `直到…` 时间输入移入独立标注行并去掉负 padding 孤儿标签。新增 8 个本地化键并补齐五语（LocalizationTests parity 通过）。
- 已观察验证（macOS 本机）：
  - `zsh Scripts/test.sh` 通过：110 项 XCTest + 29 项 Swift Testing，共 139 项零失败；含新增 `testStatusIconHonorsExplicitSize` 与 `testSettingsWindowIsResizableWithReadableDefaults`，以及既有首次引导 Return 聚焦搜索、Wi-Fi 电源确认/Escape、搜索 IME 路由测试。日志 `/tmp/fusebar-ui-test-final.log`。
  - `zsh Scripts/build.sh` 通过，日志 `/tmp/fusebar-ui-build-final.log`。
  - `render-store-screenshots.swift` 与 `render-readme-previews.swift` 独立 `xcrun swiftc -swift-version 5 -typecheck`（审计 C13 同口径 sources 数组）均退出码 0，日志 `/tmp/fusebar-c13-final.log`。两个 `.sh` 通过 `zsh -n`。
  - `zsh Scripts/render-store-screenshots.sh docs/store-screenshots` 生成 `01-status.png`、`02-search.png`、`03-preferences.png`（均 2880×1800，逐张确认非空白真实像素）；旧 `02-preferences.png` / `03-guide.png` 移除。`zsh Scripts/render-readme-previews.sh docs/previews` 五语 exit 0，新增电池五语与深色、保持唤醒五语与深色、编码深色、设置/项目深色、侧边蓝牙与保持唤醒组合等预览。
  - 人工逐张查看英文与中文最终成品（首页浅/深、搜索/空搜索、编码布局、引导、电池/Wi-Fi/声音/蓝牙/输入源/保持唤醒子菜单、设置通用/项目浅/深、三张商店营销图）；早前批次另抽查了法/日等长文案的溢出情况，后续按维护者要求只复核中英文。确认原生 switch 轨道、滑杆进度、分段选中态、主按钮均为激活 accent 蓝，无随机鼠标 hover 灰底、无光标乱入、设置底部无半截文字。
- 截图与实机边界：
  - 所有截图为生产 SwiftUI/AppKit 视图 + 示例数据（固定示例应用列表、合成 bookmark 字节仅用于显示按钮可用态）的合成渲染；侧边组合为两个面板并排的离屏构图。它们不是真实菜单栏弹出位置、屏幕录制或硬件实测证据，也未提交 App Store（商店渠道仍暂停）。
  - 预览脚本经 LaunchServices 启动临时 `.accessory` app 并在屏幕内侧短暂展示预览窗口（禁用鼠标事件）以捕获激活态原生控件，退出后焦点交还；隔离 `UserDefaults` 与进程级 `-AppleLanguages` 不修改系统设置。预览 Info.plist 不写 `LSUIElement`（实测写入会让 AppKit 按预标记 UIElement 进程画灰色非激活控件）。输出目录在 shell 侧规范化为绝对路径，避免子进程工作目录差异。
  - 未在本批重新做真机菜单栏点击位置、实时 VoiceOver 走查、Tab 全链路手工遍历或真实 Wi-Fi/蓝牙/音频硬件写入验证；相关行为以既有 XCTest 和模拟状态覆盖，安装/发布未执行。

### 2026-12-25 提交推送与本机最新版安装

- 提交 `00db126c64e48c03bff5ce8ed92908ae3fc0361f`（`Polish native menu UI and refresh current interface previews`）已推送到 `origin/main`（`70a2eba..00db126`）。推送前工作区已确认只含本次 UI/本地化/截图/脚本/文档改动。
- 安装前再次运行 `zsh Scripts/test.sh`：110 项 XCTest + 29 项 Swift Testing（139 项）零失败；Release 通用架构 `archive` 成功；经 `Distribution/Notarize.plist` 上传公证并轮询导出 stapled 应用（第 2 次轮询完成）。未创建 tag、未创建或发布 GitHub Release、未触碰 App Store。
- 导出包验证：`codesign --verify --deep --strict`、stapler validate、`spctl --assess --type execute`（`source=Notarized Developer ID`）、`lipo`（`x86_64 arm64`）、Team `N9Q47Y2LQ4`、版本 `1.6.1 (14)` 均通过；designated requirement 字符串与原 `/Applications/FuseBar.app` 完全一致（保护既有定位/蓝牙等 TCC 授权与沙盒书签）。
- 安装过程：新包先 `ditto` 暂存到 `/Applications/FuseBar.installing.app` 并复核签名；确认旧进程 `82902` 路径为 `/Applications/FuseBar.app/Contents/MacOS/FuseBar` 后 SIGTERM 退出并确认无残留；旧包原子移入废纸篓备份 `~/.Trash/FuseBar-backup-before-ui-20261225-045415/FuseBar.app`；新包改名就位。
- 安装后复核：staged/正式包签名、stapler、spctl 和 DR 再验通过；安装后二进制 SHA-256 与公证导出包一致（`92ec16be676a2ec79176300d46773be7926377b0f8443e0bf70f81b34e3ae061`）；安装包 `en.lproj` 已含新键 `使用指南 = Guide`。`open` 启动后新进程 PID `48764` 从 `/Applications/FuseBar.app/Contents/MacOS/FuseBar` 运行并持续存活超过 15 秒。尚未在本轮安装后做手工点击弹窗或硬件开关实测。

### 2026-12-26 菜单宽度收紧与音频最近使用排序（含本机安装）

- 改动：
  - 声音输出设备最近使用排序：`AudioOutputRecency`（`AudioDevice.swift`）按 `recentAudioOutputs`（上限 50 条）持久化键排序，当前输出在快照置顶，其后按最近使用（含未连接的蓝牙配对音频设备），无记录设备回退为在线路由优先再按名称排序。蓝牙在线路由（`<address>:output`）与未连接项（`bluetooth:<address>`）统一映射为 `bt:<规范化地址>` 键，避免连接状态变化后记录失效。`StatusStore` 在应用内 `selectAudioOutput` 成功及 `$snapshot.map(\.sound.deviceUID)` 变化（涵盖控制中心/硬件切换）时记录；`SoundPanel` 在每次打开 `.onAppear` 冻结输出 ID 顺序，打开期间用 `reconciling` 保持既有行位置、新插入设备追加尾部，勾选状态实时更新。
  - 宽度：主面板 `PopoverView` 320 → 300 pt（6 列运行应用图标格 42 → 38 pt）；侧边子菜单 300 → 276 pt。子菜单方向不改代码，仍为 `preferredEdge: .maxX` + AppKit 屏幕边缘翻转。
- 验证结果（本机实测命令）：
  - `zsh Scripts/build.sh` 通过（日志 `/tmp/fusebar-recency-build.log`）。
  - `zsh Scripts/test.sh` 通过：110 项 XCTest + 34 项 Swift Testing（含新增 `AudioOutputRecencyTests` 5 项：蓝牙键一致、排序回退、冻结调和、去重上限、选择成功/失败持久化），零失败（日志 `/tmp/fusebar-recency-tests.log`）。首轮有 1 项新增测试因断言漏算 `selected` 置顶失败，修正断言后全绿。
  - `zsh Scripts/render-readme-previews.sh /tmp/fusebar-previews-check` 成功（exit 0），产物尺寸确认 `status-*` 316 pt 宽（300+边距）、`sound-*`/`battery-*` 292 pt 宽（276+边距）；人工查看 `status-en.png`、`side-sound-en.png`、`side-bluetooth-en.png`（模拟示例数据离屏渲染，非真机菜单栏截图）：无图标溢出、声音说明仍两行；276 pt 下蓝牙示例名 `Studio Headphones` 尾截断为 `Studio Headp...`（有悬停 `.help` 完整名）。仓库内已提交截图未在本次刷新。
  - Release 通用架构 `xcodebuild archive` 与 `Distribution/Notarize.plist` 上传公证成功，`exportNotarizedApp` 第 2 次轮询导出 stapled 包（/tmp 路径下，未生成 release zip、未打 tag、未发布）。`codesign --verify --deep --strict`、`stapler validate`、`spctl --assess --type execute`（`Notarized Developer ID`）、`lipo`（`x86_64 arm64`）、版本 `1.6.2 (15)` 均通过；designated requirement 与原 `/Applications` 安装逐字符一致。
  - 替换安装：新包先 `ditto` 到 `/Applications/FuseBar.installing.app` 验签后，向旧进程 PID 3596 发 SIGTERM 并确认退出，旧包移入 `~/.Trash/FuseBar-backup-before-recency-20261226-153034/FuseBar.app`，新包就位并再次通过严格验签。`open` 启动后进程 PID 29403 从 `/Applications/FuseBar.app/Contents/MacOS/FuseBar` 持续存活超过 15 秒，二进制 SHA-256 与公证导出包一致（`7d1aeeaf…0700`）。本机菜单栏实际点击展开宽度与蓝牙权限弹窗是否免触发未做手工点击实测（DR 与签名不变，预期原 TCC 授权保留）。

### 2026-12-26 本地化测试收敛为中英文

- 按维护者要求，`LocalizationTests` 只覆盖 `en` 与 `zh-Hans`（语言解析与优先级、运行时翻译与英语回退、`Localizable`/`InfoPlist` 双语的键集合与非空/占位符 parity），删除日/法/西语的解析与字符串断言，不再遍历 `L10n.supported` 做全语言 parity。App 运行时五语言支持（`L10n.supported`、`ja`/`fr`/`es` 资源文件）未改动；输入法日语键盘字形测试（`InputSourceTests`）保留。`AGENTS.md` 已记录后续只写中英文本地化测试的规则。
- `zsh Scripts/test.sh` 通过：110 项 XCTest + 34 项 Swift Testing，零失败（日志 `/tmp/fusebar-bilingual-tests.log`）。本次仅测试与文档改动，未重新安装 `/Applications` 应用。

### 2026-12-26 产品落地页与 Cloudflare Pages 部署

- 落地页源码位于 `site/`（`index.html` + `assets/{tokens.css,landing.css,landing.js}` + 深浅色各 4 张原生视图渲染图）。已去掉页面内 ⌘K 搜索入口与弹层代码；深/浅色通过 `prefers-color-scheme` 自动切换并配合 `<picture>` 切换深色界面图；语言默认跟随 `navigator.language`（`zh*` → 中文，其余回退英文），右上角地球图标按钮手动切换并记忆选择。中文 h1/h2 用 `word-break: keep-all` 避免单字孤行。
- 本地 Chrome Playwright 验证：320–1920 px 扫宽中英/深浅组合无横向滚动与链接折行；`zh-CN`/`zh-TW` 默认中文，`fr-FR`/`ja-JP`/`de-DE` 回退英文；深/浅 `colorScheme` 与深色配图切换正常。
- 已提交推送 `main`（`eb4f7b1`、`e11869b`）。使用 `cf pages create` 创建 Pages 项目 `fusebar`（`fusebar.pages.dev`，production branch `main`），`npx wrangler pages deploy site --project-name fusebar --branch main` 直传 13 个静态文件；`cf pages domains create` 绑定 `fusebar.clothpath.com` 并在 zone `clothpath.com` 创建代理 CNAME 指向 `fusebar.pages.dev`。域名 `verification_data`/`validation_data` 均 `active`，证书颁发方 Google。
- 线上验证：本机系统 DNS（`100.100.100.100`）仍缓存建记录前的 NXDOMAIN（SOA 负缓存最长 1800 s），`1.1.1.1` 与 Cloudflare DoH 均已返回 Cloudflare 边缘 A 记录。通过 `--host-resolver-rules` 将正式域名指向边缘 IP 做端到端 Playwright 实测：HTTP 200、深浅图正常、默认语言与地球切换正常、DOM 无搜索框；证书与 HTTPS 正常。本地缓存过期或刷新 DNS 后即可直接解析。

### 2026-12-27 落地页 SEO / AEO / GEO 改造（本地验证，本条不含部署）

- 页面改为由 `site-src/` 模板与 `Scripts/build-site.py`（仅标准库）生成到 `site/`：英文 `/`、中文 `/zh/`，另有隐私政策、更新日志、与 Bartender 对比页（均中英两版）、双语 `404.html`、`robots.txt`、`sitemap.xml`。版本、日期与更新日志来自 `site-src/releases.json`。移除 Google Fonts，截图转为无损 WebP（逐像素比对与原 PNG 一致），介绍动画转为 723,640 字节、19.87 s 的 H.264 MP4（基于 1.3.2 版本示例数据渲染，非真机录屏）。
- `python3 Scripts/build-site.py --check` 通过（11 个文件）；缺翻译、生成物过期两种情况分别按预期以非零状态或断言失败。
- 本地静态服务器 + 无头 Google Chrome（CDP）：首页中英、对比页、更新日志、隐私政策、404 在 320/390/768/1440/1920 px 无横向溢出，控制台与请求无错误（深层未知路径按预期返回 404 页面）；查看了 390 与 1440 px 深浅色截图（中文子页面仅查看 390 浅色）。
- 跳转：仅 `/` 在 `zh-CN` 且无已保存选择、或已保存 `zh` 时跳到 `/zh/`（保留 query 与 hash）；已保存 `en`、`en-US` 浏览器、子页面均不跳转；点击语言链接写入新键 `fusebar-lang`。关闭 JavaScript 时两个首页正文与 8 条常见问题完整可见。390 px 下粘性下载条在首屏与安装区隐藏、中段显示；视频元数据加载正常（800×450）。
- Bartender 信息于当日在 `https://www.macbartender.com/` 及其 `Bartender6/support/` 页面核对；价格未显示，页面未写价格。未测试两者同时运行。
- 未验证：线上部署、Cloudflare 的 404 行为、搜索引擎与社交平台实际抓取、Safari 与真机移动浏览器。

### 2026-12-27 落地页改造上线验证

- `398c46b` 已推送 `main`，`npx wrangler pages deploy site --project-name fusebar --branch main` 部署到正式域名。部署前将语言链接的 `auxclick` 限定为中键，右键不再记录语言选择。
- 正式域名实测：8 个页面、`robots.txt`、`sitemap.xml`、视频与抽查的图片、CSS、JS 均返回 200；`/nope`、`/zh/nope/x`、`/llms.txt` 返回 404；`/zh` 与 `/index.html` 以 308 跳到规范地址。两个首页、`robots.txt`、`sitemap.xml`、`landing.css`、`landing.js` 与仓库逐字节一致。以 Googlebot、Bingbot、GPTBot、OAI-SearchBot、ClaudeBot、PerplexityBot、Baiduspider 的 UA 请求 `/zh/` 均为 200（仅模拟 UA，不代表真实爬虫已抓取）。
- 应用内浏览器（`en-US`）实测：首页无横向溢出、控制台无错误、视频元数据加载正常；点击语言链接进入 `/zh/` 并保存 `zh`，之后访问 `/?a=1#faq` 跳到 `/zh/?a=1#faq`。
- 浏览器 UA 访问正式域名时，Cloudflare 在边缘注入 `static.cloudflareinsights.com` 统计脚本；仓库与 `pages.dev` 地址均无此脚本。未改动 Cloudflare 设置。
- GitHub 仓库的描述、主页与 12 个 topics 已设置并回读确认。
- 未验证：Safari、真机移动浏览器、Google 富媒体结果测试、社交平台分享预览、搜索引擎实际收录。
- 后续决定：保留 Cloudflare 网站统计。中英文隐私页新增“关于本网站”一节，上报字段依据 Cloudflare Web Analytics 官方文档；首页常见问题写明“无统计埋点”指应用。

### 2026-12-27 落地页 SEO / AEO / GEO 第二轮（本地验证，未部署）

- 改动：首页新 H1、信息表、三类工具对比表和 13 条带锚点的常见问题；JSON-LD 改为 `@graph`；每页生成 `index.md`；新增 `_headers`、`favicon.ico`、IndexNow 密钥文件和 `--indexnow` 命令；下载按钮直连当前版本 ZIP；`tokens.css` 并入 `landing.css`。`updated:` 表示内容修改日期，`checked:` 表示事实核对日期，两者分开维护。
- `python3 Scripts/build-site.py --check` 通过（19 个文件）。本地静态服务器 + 应用内浏览器：8 个页面在 1280/768/375/320 px 共 32 种组合无横向溢出，页内锚点有效、无重复 id、JSON-LD 可解析、每页一个 H1；1280 px 下引用的同源资源均返回成功；首页控制台无错误。截图查看了中文首页（浅色及深色 1280）、英文首页（深色 375）和中文对比页（深色 1280）。
- 直链 ZIP 返回 200，大小 3,222,701 字节，与 GitHub 附件一致。Caffeine 与 Bartender 的说法于当日对照官网；Caffeine 官网未标价格，页面据此写明。卸载步骤只对照了代码与本机容器目录，没有实际执行。
- `_headers` 仅用本地 `wrangler pages dev` 模拟；`--indexnow` 仅在替换网络请求后运行，未向 IndexNow 提交。
- 未验证：线上响应头与 `pages.dev` 的 noindex、IndexNow 接受密钥、Google 富媒体结果测试、Safari 与真机移动浏览器、搜索引擎与 AI 实际引用。

### 2026-12-27 落地页第二轮上线验证

- `6bcc5b2` 已推送 `main`，并用 `npx wrangler pages deploy site --project-name fusebar --branch main` 部署到正式域名。
- 逐一请求 37 个文件，均返回 200，其中 35 个与仓库逐字节一致。中英文隐私页的差异来自 Cloudflare 边缘的邮箱保护：邮箱链接被改写并注入解码脚本；`pages.dev` 上的英文隐私页与仓库一致。未改动 Cloudflare 设置。
- 响应头：`.md` 为 `text/markdown; charset=utf-8` 且带 `noindex`；`fusebar.pages.dev` 与本次部署的预览域名带 `noindex`；正式域名的 HTML 不带。
- `/nope` 返回 404。已删除的 `/assets/tokens.css` 在 `pages.dev` 返回 404，在正式域名仍由边缘缓存返回 200；页面已不引用它。
- 应用内浏览器打开正式域名 `/zh/`：无横向溢出、无损坏图片、控制台无错误，JSON-LD 可解析。首页的 ZIP 直链返回 200。
- IndexNow：首次运行因 python.org 版 Python 缺少根证书而失败，请求未发出；脚本改用 macOS 的 `/etc/ssl/cert.pem`（证书校验保持开启）后，8 个网址提交成功，返回 HTTP 202（已接收，密钥待对方验证）。
- 未验证：IndexNow 的密钥验证结果、Google 富媒体结果测试、Safari 与真机移动浏览器、搜索引擎与 AI 实际引用。

### 2026-12-30 落地页第三轮：指南、多语言、发布流程（本地验证）

- 改动：新增 4 个中英文指南页（保持唤醒、切换声音输出、不用 Dock 切换应用、打字打开应用）和日、法、西语首页；中、日、法、西语首页使用对应语言的界面图，没有的回退英文图；统一 JSON-LD 实体并补 `WebPage`、`FAQPage`、面包屑；新增 Atom 订阅、`llms.txt`、视频与图片站点地图、每页分享图；CSS 内联、JS 带内容哈希；`--og`、`--strings`、`--deploy` 命令；`site.yml` 在 CI 运行 `--check`；新增 `Casks/fusebar.rb`。
- `python3 Scripts/build-site.py --check` 通过（44 个文件）。无头 Chrome 检查 20 个页面 × 320/390/1280 px × 浅色/深色共 120 个视图：无横向溢出、脚本错误、4xx 或损坏图片。每页一个 H1，无重复 id，JSON-LD 可解析，站内链接与页内锚点均有效。
- 本地 Lighthouse 移动端（`/`、`/ja/`、`/keep-mac-awake/`、`/zh/switch-audio-output-mac/`）：性能 99、99、100、100，无障碍、最佳实践、SEO 均为 100。
- Cask 的 sha256 与 GitHub 附件摘要及实际下载文件一致，`brew style` 与 `actionlint` 通过；没有实际安装。
- 界面图由应用视图配合示例数据渲染，不是真机截图。日、法、西语文案由模型翻译，未经母语者校对。
- 未验证：Safari 与真机移动浏览器、Google 富媒体结果测试、社交平台分享预览、搜索引擎与 AI 实际引用。

### 2026-12-30 落地页第三轮上线验证

- `7105b6f` 已推送 `main`，GitHub Actions 的 `site.yml` 通过；用 `python3 Scripts/build-site.py --deploy` 部署到正式域名。
- 部署后立即逐一请求 135 个文件，有 7 个网址返回旧内容或 404；几分钟后复查，133 个与仓库逐字节一致，其余 2 个是隐私页，差异来自 Cloudflare 的邮箱保护。原因是边缘节点尚未同步，而 `--deploy` 当时只等首页更新。现已改为等站点地图内全部网址返回成功后再提交 IndexNow（用模拟网络测试，未再次实际部署）。
- 无头 Chrome 对正式域名重复 120 个视图的检查，无问题。线上 Lighthouse 移动端：`/` 100、`/ja/` 98、`/zh/keep-mac-awake/` 100，其余各项均为 100。
- 响应头符合预期：HTML 每次重新验证，`landing.js?v=` 长期缓存，订阅为 `application/atom+xml`，`llms.txt` 与 `.md` 带 `noindex`，不存在的路径返回 404。以 Googlebot、bingbot、GPTBot、OAI-SearchBot、ClaudeBot、PerplexityBot 的 UA 请求指南页均为 200（仅模拟 UA）。
- IndexNow：部署时与同步完成后各提交一次，19 个网址均返回 HTTP 200。
- Homebrew 7 默认拒绝加载未信任的第三方 tap：`brew tap` 成功，`brew fetch` 被拒绝。两份 README 已补上 `brew trust --cask` 一步；没有在本机执行信任，因此完整的 Homebrew 安装流程仍未验证。

### 2027-01-01 介绍片换成 1.7.0 v3（24 秒）

- 来源：`videos/fusebar-24s-v3`（未纳入 git）用 HyperFrames 0.8.137 渲染，1920×1080、30 fps、24.000 s、720 帧，带配乐。面板由 1.7.0 源码配合示例数据离屏渲染，桌面和窗口是绘制的，不是实机录屏。配乐为 sdacfn 的 “Still”（CC0，https://opengameart.org/content/still）。
- README：隔帧取 360 帧，缩到 800×450，`img2webp -kmax 1 -sharp_yuv -lossy -q 70 -m 6`，相同帧合并后 351 帧，3,829,544 字节，无限循环、无声。
- 官网：1280×720 H.264 + AAC，2,257,024 字节，默认静音、可在播放器里打开声音；封面换成片头画面。五种语言的标题和说明同步改写，日、法、西语由模型翻译，未经母语者校对。
- 检查：浏览器内量了 53 个动作落点，52 个与节拍相差 30 ms 以内，开场变焦约早 87 ms；成片音轨与配乐源文件无偏移；响度 -16.8 LUFS，真峰值 -2.6 dBFS。成片由用户看过并确认。
