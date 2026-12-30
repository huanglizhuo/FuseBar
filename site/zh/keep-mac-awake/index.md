Canonical: https://fusebar.clothpath.com/zh/keep-mac-awake/

更新日期：2026-12-30

# 怎么让 Mac 不自动睡眠

作者：[Huang Lizhuo](https://github.com/huanglizhuo) · 更新于 2026 年 12 月 30 日

**简短回答**：想长期生效，就改“系统设置”里的时间；只为跑完一个任务，用终端命令 `caffeinate`；想在菜单栏随手开关，用 Caffeine 或 FuseBar 的“保持唤醒”。注意：用 FuseBar 时，合上屏幕后 Mac 仍会睡眠。

## 在系统设置里修改睡眠选项

以下步骤依据 Apple 当前的使用手册。不同 macOS 版本的名称略有差异，部分选项是否出现也取决于机型。

1. 打开苹果菜单 >“系统设置”>“锁定屏幕”，把使用电池和使用电源适配器时“不活跃时关闭显示器”的时间调长。
2. 笔记本：打开“电池”，点按“选项”，开启“使用电源适配器供电且显示器关闭时，防止自动进入睡眠”。
3. 台式机：打开“能耗”（macOS 14 中叫“节能”），开启“显示器关闭时，防止自动进入睡眠”。

这些设置会一直有效，直到你改回去，适合长期都需要这样用的 Mac。

## 用终端命令 caffeinate

`caffeinate` 是 macOS 自带的命令，不用安装。只有它在运行时才阻止睡眠，按 Control-C 结束。

- `caffeinate -d`：阻止显示器睡眠。
- `caffeinate -d -t 3600`：同上，持续 3600 秒，即 1 小时。
- `caffeinate -i make`：在 `make` 命令结束前阻止系统因闲置而睡眠。
- `caffeinate -s`：阻止系统睡眠，仅在接通电源时有效。

其他参数可以用 `man caffeinate` 查看。

## 用 Caffeine

Caffeine 是一个开源的菜单栏小工具。点一下杯子图标，Mac 就不会自动睡眠、调暗屏幕或启动屏幕保护程序，再点一下关闭；右键或按住 Command 点按可打开偏好设置和定时选项。当前版本需要 macOS 11 或更高版本。

## 用 FuseBar 的“保持唤醒”

FuseBar 是一款免费的菜单栏应用，支持 macOS 14 及以上版本。面板里自带“保持唤醒”：屏幕保持常亮，Mac 也就不会睡眠。

1. 点击菜单栏上的 FuseBar 圆环。
2. 打开“保持唤醒”这一行。编码布局没有这一行，在搜索框输入“保持唤醒”，选“保持唤醒”或“保持唤醒 1 小时”即可。
3. 选择“不限时”、1 小时、5 小时，或“直到…”并设定时刻；选“关闭”停止。

![FuseBar 面板与“保持唤醒”侧边菜单中的时长选项（示例数据）](https://fusebar.clothpath.com/assets/img/side-keep-awake-zh.webp)

“保持唤醒”侧边菜单（示例数据）。

Mac 过热时，FuseBar 会自动停止保持唤醒。退出 FuseBar 时仍在运行的会话，下次启动会继续，除非设定的结束时间已过。脚本可以用 `open "fusebar://awake/stop"` 结束会话；出于安全考虑，没有用于开启的链接。

## 合上屏幕会怎样

FuseBar 的“保持唤醒”管不了合盖：即使会话正在进行，合上屏幕后 Mac 也会睡眠。下载或编译需要继续时，请不要合盖。FuseBar 也不会修改“系统设置”里的睡眠选项。

## 该用哪一种

| 办法 | 适合 | 如何结束 |
| --- | --- | --- |
| 系统设置 | 长期习惯，无需安装 | 手动改回设置 |
| `caffeinate` | 习惯用终端、给脚本任务用 | Control-C、超时，或所跟随的命令结束 |
| Caffeine | 只要一个菜单栏开关 | 再点一下，或到达设定时长 |
| FuseBar | 希望和声音、蓝牙、应用切换放在一处 | 手动关闭、到时，或 Mac 过热 |

## 常见问题

### FuseBar 能让 MacBook 合盖不睡眠吗？

不能。即使“保持唤醒”正在运行，合上屏幕后 Mac 仍会睡眠。

### 怎样关闭屏幕但让 Mac 继续运行？

让显示器照常关闭，同时在“电池 > 选项”或“能耗”里开启“防止自动进入睡眠”。终端里的 `caffeinate -i` 只阻止闲置睡眠，不强制屏幕常亮。

### Mac 有没有自带的防睡眠命令？

有，就是 `caffeinate`。它是 macOS 的一部分，用 `man caffeinate` 可以查看全部参数。

### FuseBar 可以代替 Caffeine 吗？

如果需求是屏幕常亮、Mac 不睡眠，可以，支持定时和不限时。如果只要一个防睡眠开关，Caffeine 更小巧。

## 资料来源

核对日期：2026-12-30。`caffeinate` 参数依据 macOS 自带的手册页。

- [Apple：设定 Mac 的睡眠和唤醒设置](https://support.apple.com/zh-cn/guide/mac-help/mchle41a6ccd/mac)
- [Apple：同一页面的 macOS 14 版本（英文）](https://support.apple.com/guide/mac-help/mchle41a6ccd/14.0/mac/14.0)
- [caffeine-app.net](https://www.caffeine-app.net/)

[下载 FuseBar（macOS）](https://github.com/huanglizhuo/FuseBar/releases/download/v1.6.3/FuseBar-1.6.3-macOS.zip)

## 相关页面

- [切换声音输出](https://fusebar.clothpath.com/zh/switch-audio-output-mac/)
- [不用程序坞切换应用](https://fusebar.clothpath.com/zh/switch-apps-without-dock/)
- [打字打开应用](https://fusebar.clothpath.com/zh/open-mac-apps-by-typing/)
- [FuseBar 和 Bartender 对比](https://fusebar.clothpath.com/zh/fusebar-vs-bartender/)
- [FuseBar 首页](https://fusebar.clothpath.com/zh/)
