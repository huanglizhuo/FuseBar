# FuseBar 保持唤醒与合盖运行 PRD

> **2026-12-20 更新：合盖运行与特权 helper 已放弃并从代码中删除。** 沙盒应用无法通过 `SMAppService.daemon` 注册 daemon（BTM 拒绝，见 VALIDATION V7），放弃沙盒不值得。现仅保留级别 A（防闲置，IOPM 断言）；下文 B 级、helper、合盖、电池确认与相关验证项仅作历史记录，不再实施。

> 状态：A 级已实施，B 级已放弃（见上）。2026-12-20 维护者决策：只发 GitHub 渠道（App Store 暂停），电池合盖自动停止阈值默认 20% 且允许关闭，菜单栏图标管理（Thaw 类）不做。采纳后 [PLAN.md](PLAN.md) 的对应章节以本文为准。

## 1. 背景与目标

主场景是远程 vibe coding：MacBook 不接外接显示器、合盖，继续跑 SSH 会话、编码 agent、构建与下载。插电是常态，但也要支持电池，并让用户清楚知道电池合盖的代价。

目标：

- 一键保持唤醒（类 Caffeine），有时长、有可见指示、有自动结束条件。
- 合盖继续运行（类 Amphetamine 合盖模式），插电与电池都支持，电池模式有明显提示和自动保护。
- 任何异常（崩溃、强退、重启、拔电、过热）都把系统睡眠设置恢复原状，不留下“永远不睡”的 Mac。

## 2. 决策记录

| 日期 | 决策 |
| --- | --- |
| 2026-12-20 | App Store 渠道暂停，只发 GitHub（Developer ID + 公证）。因此合盖所需的特权 helper 直接进主 target，不拆构建配置；恢复 App Store 时见 §11 |
| 2026-12-20 | 电池合盖自动停止阈值默认 20%，用户可关闭 |
| 2026-12-20 | 保持唤醒期间 Orb 必须有可见指示 |
| 2026-12-20 | 菜单栏图标管理不做，评估见 §12 |

## 3. 能力分级

| 级别 | 作用 | 实现 | 权限 |
| --- | --- | --- | --- |
| A 防闲置 | 按 Caffeine 行为：屏幕保持常亮，系统随之不睡眠；不提供开关（2026-12-20 改，原先只防系统睡眠，屏幕熄灭后用户以为失效） | `IOPMAssertionCreateWithName`：`kIOPMAssertionTypePreventUserIdleDisplaySleep`（等价 `caffeinate -d`） | 无 |
| B 合盖运行 | 合盖、苹果菜单“睡眠”以外的情况下保持运行 | 特权 helper 设置 `SleepDisabled`（等价 `pmset -a disablesleep 1`），结束时恢复 | 管理员一次性批准后台项目 |
| 外接显示器 | 系统原生合盖模式（显示器 + 电源 + 输入设备） | 不需要 B，只给说明 | 无 |

依据：SDK `IOPMLib.h` 明确写明公开 assertion 不阻止合盖睡眠（*"The system may still sleep for lid close, Apple menu, low battery"*）；唯一相关的 `kIOPMAssertionTypePreventSystemSleep` 标为 *"Deprecated in 10.9 … not supported"*，且电池下无效。所以电池合盖只能走 B。

> 2026-12-20 按维护者要求，时长预设精简为 关闭 / 不限时 / 1 小时 / 5 小时 / 直到…，并删除电池 20% 自动停止（`batteryFloor`）；下文相关描述已作废。

## 4. 会话模型

一次保持唤醒 = 一个会话：

```
Session
  mode:          idle | lid          // A 或 A+B
  endsAt:        Date?                // nil = 不限时
  batteryFloor:  Int?                 // 默认 20；nil = 用户关闭
  startedOnBattery: Bool
```

状态：`off → active → off`。结束时记录 `EndReason`：`user | timer | batteryFloor | thermal | remoteStop | appExit | helperLost | powerSettingDrift`，并保存会话摘要（开始/结束时间、起止电量、原因）供开盖后展示。只在本机保存最近一次摘要。

时长预设：不限、15 分钟、1 小时、2 小时、5 小时、直到指定时间。

A 级会话在 FuseBar 进程内持有 assertion，进程退出时系统自动释放。B 级会话的状态在 helper 中，见 §7。

## 5. 边界情况

| 情况 | 行为 |
| --- | --- |
| 开盖使用 | A 级即可；B 级开着也无副作用 |
| 接外接显示器后合盖 | 系统原生合盖；B 级会话照常保持，不重复设置 |
| 开启前 `SleepDisabled` 已是 1（用户自己设的） | helper 不改写，结束时也不恢复为 0；界面说明“系统已禁止睡眠，由你此前的设置决定” |
| 插电开启，合盖中拔电 | 会话继续，切换到电池策略（阈值生效），发通知，Orb 切换为电池合盖指示 |
| 电池开启，合盖中插电 | 会话继续，阈值暂停生效 |
| 电量 ≤ 阈值 | 结束会话并恢复睡眠设置；合盖状态下系统随即正常睡眠/休眠，避免没电硬关机 |
| 用户关闭阈值 | 允许。须验证 `SleepDisabled=1` 时 macOS 临界电量是否仍强制睡眠（§9 V3）；若不会，界面必须明确告知“可能耗尽电量后直接关机，未保存的内容会丢失”，是否保留不可关闭的 5% 兜底由维护者在 V3 结果出来后决定 |
| `ProcessInfo.thermalState` ≥ `.serious` | 立即结束（合盖塞包里的主要风险），原因记为 thermal |
| 到达 `endsAt` | 结束 |
| 用户在苹果菜单选“睡眠” | 系统照常睡眠；唤醒后会话若未过期则继续 |
| FuseBar 正常退出 | 先结束会话并等待 helper 确认恢复 |
| FuseBar 崩溃 / 被强退 | helper 检测到 XPC 连接断开，立即恢复睡眠设置 |
| 重启或 helper 自身重启 | helper 启动时发现残留标记 → 恢复睡眠设置并清除标记 |
| Apple Silicon 插拔电后设置被系统改回 | 监听 IOPS 电源变化，helper 读回 `SleepDisabled`；被改回则重新下发，仍失败则结束会话并记为 powerSettingDrift（Amphetamine 记录过此类问题，需 V4 验证） |
| helper 未批准 / 未安装 / 版本不匹配 | B 级不可用并显示原因与“去系统设置批准”按钮；A 级不受影响 |
| 远程结束 | `fusebar://awake/stop`（见 §8） |
| 屏幕锁定 / 快速用户切换 | 会话不受影响；需验证锁屏合盖下 SSH 与 Wi-Fi 保持（V6） |

## 6. 提示与指示

### Orb

用现有底部提示位，不新增位置，不加角标。新优先级（插电时“充电”最常见，保持唤醒必须排在它前面，否则主场景下看不到）：

**严重低电 → Wi-Fi 断开 → 电池合盖中 → 低电 → 保持唤醒 → 充电 → 静音**

- `OrbBadge` 新增 `lidOnBattery`、`keepAwake` 两个 case；`badge(_:)` 按上表排序。保持唤醒指示不受电池/Wi-Fi/声音指标开关影响（它表示的是 FuseBar 自己开启的状态）。
- 符号在 22 pt 菜单栏实际尺寸下预览后再定。候选：保持唤醒 `cup.and.saucer.fill` / `sun.max.fill` / `powersleep`；电池合盖需与之区分且带警示意味。底部位约 6 pt，咖啡杯可能糊。
- 悬停 tooltip 与 VoiceOver：“保持唤醒 · 剩余 42 分钟”“合盖运行 · 使用电池 · 低于 20% 自动停止”。

### 弹窗

- 状态区新增一行“保持唤醒”（左图标、标题/当前值、右箭头），点击打开独立侧边子菜单，复用 `SideSubmenu`。
- 子菜单内容：开关、时长预设、“合盖继续运行”开关、电池阈值（20% / 关闭）、helper 状态与批准入口。
- 搜索动作：“保持唤醒 1 小时”“停止保持唤醒”等，进入现有搜索动作索引，日后可被 [条件触发器](TRIGGERS_PLAN.md) 复用（如“接入电源 → 保持唤醒”）。

### 电池模式的明显提示

合盖后用户看不到菜单栏，所以提示集中在合盖前与开盖后：

1. **开启时**：电池供电下开启合盖运行，弹出确认：当前电量、系统预估剩余时间（IOPS time-to-empty，未知时如实写未知）、自动停止阈值、发热与放包里的风险。阈值已关闭时措辞加重。
2. **会话中拔电**：系统通知（需要通知授权，可选；被拒绝时降级为 Orb 指示 + 开盖摘要）。
3. **开盖回来**：弹窗顶部一次性横幅：“合盖运行 3 小时 12 分 · 电量 82% → 31% · 因低于阈值于 3:40 自动结束”。

## 7. Helper 架构与安全

```
FuseBar.app (sandbox) ──NSXPCConnection──▶ FuseBarAwakeHelper (LaunchDaemon, root)
                                            setLidAwake(on) / status()
```

- 安装：`SMAppService.daemon(plistName:)`，plist 放 `Contents/Library/LaunchDaemons`，helper 可执行文件随 app 签名与公证。状态 `.requiresApproval` 时调用 `SMAppService.openSystemSettingsLoginItems()`。设置里提供“移除 helper”（`unregister`）。
- **调用方校验（必须）**：helper 以 root 运行，必须用 `NSXPCListener.setConnectionCodeSigningRequirement` 限定调用方为 Team `N9Q47Y2LQ4` 且 bundle ID `com.clothpath.fusebar`。不校验则本机任何进程都能关掉系统睡眠。
- 接口最小化：只有开、关、读状态三件事，不接受任意参数或命令。实现可直接调用 `/usr/bin/pmset -a disablesleep 0|1` 并读回 `pmset -g`，不使用私有 SPI。
- 恢复保证：开启前把原值写入 `/Library/Application Support/FuseBar/` 下的标记文件；客户端断开、收到 SIGTERM、启动时发现标记，三条路径都恢复原值。
- 沙盒：主 app 现为沙盒应用，连接 daemon 的 Mach 服务需要 `com.apple.security.temporary-exception.mach-lookup.global-name` 例外；沙盒应用能否注册 daemon 需 V7 验证。若不行，鉴于 App Store 已暂停，GitHub 版可去掉沙盒，届时同步更新 entitlements 说明与 [PRIVACY.md](PRIVACY.md)。
- 发布：`release.yml` 的验证步骤增加 helper 的签名、Team ID 与公证检查；`Distribution/README.md` 记录安装与卸载路径。

## 8. 远程控制

`fusebar://awake/stop` 结束当前会话，远程时可在 SSH 里 `open "fusebar://awake/stop"`（V8 验证 SSH 会话能否触发 GUI 会话中的 URL）。

**只开放 stop，不开放 start。** 任何本地应用或网页都能打开自定义 URL，开放 start 等于允许网页让 Mac 在电池下合盖不睡。开启只能通过 FuseBar 界面或用户自己配置的触发器。

## 9. 验证清单（真机，结果写入 VALIDATION.md）

| # | 项 | 方法 |
| --- | --- | --- |
| V1 | 插电、无显示器时，`caffeinate -s` 能否挡住合盖睡眠 | 合盖 5 分钟，`pmset -g log \| grep -iE "clamshell\|sleep"`。仅作对照；B 级不依赖它 |
| V2 | 电池下 `SleepDisabled=1` 合盖保持运行 | 合盖 10 分钟，远程 SSH 持续 ping |
| V3 | `SleepDisabled=1` 时临界电量是否仍强制睡眠 | 低电量下观察 `pmset -g log`；决定是否需要 5% 兜底 |
| V4 | Apple Silicon 插拔电后 `SleepDisabled` 是否被改回 | 会话中插拔 3 次，每次读回 |
| V5 | 合盖时内屏是否熄灭 | 观察 + `pmset -g log` |
| V6 | 合盖、锁屏下 Wi-Fi 与 SSH 是否保持 | 远程连续 30 分钟操作 |
| V7 | 沙盒主 app 能否注册 daemon 并连接其 Mach 服务 | 原型 |
| V8 | SSH 中 `open fusebar://…` 能否送达 | 远程执行 |
| V9 | 崩溃恢复 | `kill -9` FuseBar 后读回 `SleepDisabled` |
| V10 | 重启恢复 | 会话中强制重启后读回 |
| V11 | 热保护 | 合盖放包内（谨慎、短时）或模拟 `thermalState` |

不得把模拟结果写成真机验证。

## 10. 分期

| 阶段 | 内容 | 估时 |
| --- | --- | --- |
| P1 | A 级：assertion、时长、自动结束（时长/阈值/热）、Orb 指示、状态行与子菜单、搜索动作、本地化五语、单元测试（优先级、会话结束条件） | 2–3 天 |
| P2 | V1–V8 中不依赖 helper 的部分，以及 helper 原型（V7） | 1–2 天 |
| P3 | B 级：helper、XPC、调用方校验、恢复保证、电池提示三件套、远程 stop、发布验证、V2–V11 | 1.5–2 周 |

## 11. 恢复 App Store 时

两个渠道当前共用同一个 Release archive。恢复 App Store 前须拆分：增加 Direct 构建配置与编译条件，release.sh 走 Direct，App Store 构建不含 helper、不显示合盖运行，只保留 A 级。

## 12. 非目标

- **菜单栏图标管理（Thaw / Ice / Bartender 类）**：不做。2026-12 评估 Thaw：核心代码约 97k 行 Swift（另有约 88k 行测试），macOS 14 / 15–26 / 27 三条独立版本线，依赖 `CGS*` / `SLS*` 私有 API，必需辅助功能权限（macOS 27.3 起改为 System & App Protection Override 并附系统警告），GPL-3.0 不可复用。自研估计单系统版本 4–8 周且长期维护成本高，并破坏 FuseBar 零权限的定位。Thaw 3 的 `thaw://get-items` / `get-item-image` / `open-item` 可作为日后低成本对接路径，但仅支持 macOS 27。
- 按进程、下载、网络活动自动保持唤醒：留给条件触发器。
- 合盖时强制关闭内屏、调整 `hibernatemode` 等其它 pmset 设置。
- App Store 渠道上的合盖运行。

## 13. 文档与隐私影响

实施时同步：PLAN.md 产品原则例外（GitHub 版特权 helper，仅用于睡眠设置）、PRIVACY.md（无数据外传；helper 只改睡眠设置）、README 功能列表与卸载说明、VALIDATION.md 真机结果、五语本地化。
