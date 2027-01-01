Canonical: https://fusebar.clothpath.com/zh/

更新日期：2027-01-01

# FuseBar：免费的 Mac 菜单栏工具

少一排图标，多一块屏幕。

FuseBar 是一款免费的原生 macOS 菜单栏应用，把系统状态、应用切换、声音、蓝牙、输入源和保持唤醒收进菜单栏的一颗圆环。

收起 Dock 和重复的系统图标，常用的事都从这颗圆环进入。

[下载 macOS 版](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip) [在 GitHub 查看源码 ↗](https://github.com/huanglizhuo/FuseBar)

免费 · 需要 macOS 14 或更高版本 · 支持 Apple 芯片与 Intel · 已通过 Apple 公证

版本 1.7.0 · 2026 年 12 月 31 日发布 · [更新日志](https://fusebar.clothpath.com/zh/changelog/)

![FuseBar 首页面板：运行中的应用、搜索、状态行和音量控制（示例数据）](https://fusebar.clothpath.com/assets/img/home-panel-zh.webp)

首页面板，由应用真实视图渲染示例数据。

## 24 秒看懂 FuseBar

[下载介绍动画（MP4）](https://fusebar.clothpath.com/assets/fusebar-intro.mp4)

有配乐和字幕，没有旁白：菜单栏亮起红色 15%，能耗面板列出最耗电的 App，找到忘了关的 node 进程，确认后结束；四个状态图标合成一个圆环，打字连上 AirPods、打开 Xcode，保持唤醒让屏幕常亮，收起 Dock 后用 ⌘1–⌘3 切换应用，最后圆环变成应用图标。面板由 FuseBar 1.7.0 配合示例数据渲染，不是真机录屏。

## 在侧边菜单里切换 Wi-Fi、蓝牙和声音输出

声音、Wi-Fi、蓝牙、电池、输入源和保持唤醒都在面板旁展开。声音输出按最近使用排序（包括未连接的蓝牙耳机），菜单开着时行位置保持稳定。

- 声音 — 连接配对的蓝牙耳机并切换输出，一步完成。
- Wi-Fi — 加入个人网络；网络名称权限可选开启。
- 保持唤醒 — 类似 caffeinate：不限时、1 或 5 小时，或直到设定时刻；Mac 过热时自动停止。合上屏幕仍会睡眠。

[Mac 如何切换声音输出](https://fusebar.clothpath.com/zh/switch-audio-output-mac/) [如何让 Mac 保持唤醒](https://fusebar.clothpath.com/zh/keep-mac-awake/)

![FuseBar 主面板与 Wi-Fi 侧边子菜单（示例数据）](https://fusebar.clothpath.com/assets/img/side-wifi-zh.webp)

侧边子菜单贴在父行旁边展开，靠近屏幕边缘时由系统自动翻到另一侧。

## 打字打开应用、连接设备

输入名字，按回车。一个搜索框按名称、首字母或拼音打开应用，也能切换声音输出、连接蓝牙设备、切换输入源和打开系统设置面板。

- 快速打开 — 录制一个全局快捷键，按下即打开 FuseBar 并聚焦搜索框。
- ↵ — 执行选中的结果，名称右侧写明分类与动作。
- → ← — 打开状态侧边菜单，或退回面板。
- ⌘1–9 — 菜单保持打开时，直接切换前九个运行中的应用。

[如何打字打开 Mac 应用](https://fusebar.clothpath.com/zh/open-mac-apps-by-typing/)

![在 FuseBar 中搜索时列出声音输出与蓝牙设备，并标明各自动作（示例数据）](https://fusebar.clothpath.com/assets/img/search-zh.webp)

声音与蓝牙结果会在你按回车前写明将要执行的动作。

## 收起 Dock，应用和项目照样随手打开

编码布局用紧凑图标代替状态行，并给出当前项目的文件夹、预览地址和仓库链接，用你已经在用的工具打开。

- 应用 — 最多 12 个运行中的应用，最近使用优先；右键可退出。
- 项目 — 在 Finder、VS Code、Cursor、Zed、Xcode 或终端中打开。
- 低电提醒 — 未接电源低于 20% 时，图标默认显示红色百分比和感叹号，可在设置中恢复圆环。

[不用 Dock 如何切换应用](https://fusebar.clothpath.com/zh/switch-apps-without-dock/)

![FuseBar 编码布局：运行应用、紧凑状态图标和项目入口（示例数据）](https://fusebar.clothpath.com/assets/img/coding-zh.webp)

编码布局把状态收进一行，把当前项目放在手边。

## FuseBar 的功能、隐私与限制

做什么、不碰什么，都按应用当前的实际行为写清楚。

**免费、原生**

用 Swift 和 AppKit 编写，通用架构，Developer ID 签名并经 Apple 公证。

无账号、无广告、无订阅、无统计埋点，也不在后台检查更新。

**菜单栏圆环**

外环是电量，中心是网络或声音，下方是四个音量点和一个按优先级显示的状态标记。

读不到的数值留空或显示未知，不猜测。

**五种界面语言**

应用界面支持简体中文、英文、日文、法文和西班牙文。

跟随 Mac 的首选语言。

**输入源**

用原生图标选择任一已启用的输入源；切换后圆环可短暂提示，也可常驻显示。

第三方输入法内部的中英切换可能不改变系统输入源。

**能耗**

查看整机功耗和 CPU 能耗最高的 8 个应用，给出建议，并可直接退出。

只在面板打开时测量；应用数值不含屏幕和图形处理器。

**数据与权限**

偏好与最近使用列表只保存在本机设置中；复制的诊断摘要会隐去设备、网络和项目名称。

蓝牙权限可选；定位权限仅用于获取 Wi-Fi 名称，从不读取地理坐标。

**菜单栏与 Dock**

重复的系统图标由你在系统设置中手动隐藏，Dock 自动隐藏也由你自己开启，应用内提供对应设置入口。

FuseBar 不移动、不注入、不隐藏其他菜单栏图标，也不修改 Dock 设置。

**网络与硬件边界**

Wi-Fi 状态只代表网络连接状态，不代表互联网一定可达。

部分低功耗蓝牙配件或仅支持硬件调节音量的设备存在限制。

## FuseBar 的价格、系统要求和下载

| 项目 | FuseBar |
| --- | --- |
| 价格 | 0 元，没有内购 |
| 当前版本 | 1.7.0，2026 年 12 月 31 日发布 |
| 下载 | [FuseBar 1.7.0 ZIP](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip)（3.4 MB） |
| 系统要求 | macOS 14 或更高版本 |
| 处理器 | Apple 芯片与 Intel |
| 界面语言 | 简体中文、英文、日文、法文和西班牙文 |
| 权限 | 蓝牙和定位，均可选 |
| 发布方式 | GitHub Releases，使用 Developer ID 签名并经 Apple 公证 |

信息核对日期：2026-12-27

## FuseBar、Bartender 还是 Caffeine？

它们是不同类型的工具。FuseBar 不能代替菜单栏管理工具。

| 项目 | FuseBar | 菜单栏管理工具，如 Bartender | 防睡眠工具，如 Caffeine |
| --- | --- | --- | --- |
| 主要用途 | 状态、应用切换和设备操作集中在一个面板 | 管理菜单栏图标的显示 | 阻止 Mac 睡眠、屏幕变暗和启动屏幕保护程序 |
| 隐藏其他应用图标 | 否 | 是 | 官网未列出此功能 |
| 让 Mac 保持唤醒 | 可以，用“保持唤醒”；合上屏幕仍会睡眠 | 官网未列出此功能 | 可以，并可设定时长 |
| 价格 | 免费 | Bartender 付费，可免费试用 | Caffeine 开源（MIT 许可证），官网没有标价 |
| 适合这种情况 | 想把状态和常用操作放在一处 | 想隐藏或重新排列其他应用的图标 | 只需要一个阻止睡眠的菜单栏开关 |

资料来源：Bartender 的信息来自 [FuseBar 与 Bartender 对比](https://fusebar.clothpath.com/zh/fusebar-vs-bartender/)页（附官网链接）；Caffeine 的信息来自 [caffeine-app.net](https://www.caffeine-app.net/)。核对日期：2026-12-27

## 关于 FuseBar 的常见问题

### 怎样让 Mac 不进入睡眠？

开启一次“保持唤醒”会话，在你停止它或时间到之前，屏幕常亮、Mac 不睡眠。在 FuseBar 中打开“保持唤醒”，选择不限时、1 或 5 小时，或指定时刻；合上屏幕后 Mac 仍会睡眠。[查看让 Mac 保持唤醒的方法](https://fusebar.clothpath.com/zh/keep-mac-awake/)

### 怎样快速切换 Mac 的声音输出？

在菜单栏里点选输出设备，或在搜索框里输入它的名字。FuseBar 把最近使用的输出排在前面（包括未连接的蓝牙耳机），连接和切换一步完成。[查看 Mac 切换声音输出的方法](https://fusebar.clothpath.com/zh/switch-audio-output-mac/)

### 不用 Dock，怎样在 Mac 上打开应用？

开启 Dock 自动隐藏，然后输入名字来打开应用。FuseBar 的搜索框按名称、首字母或拼音查找已安装的应用，面板里列出最多 12 个运行中的应用。[查看不用 Dock 切换应用的方法](https://fusebar.clothpath.com/zh/switch-apps-without-dock/)

### 怎样隐藏 Mac 菜单栏里重复的系统图标？

在“系统设置 → 菜单栏”（较早版本的 macOS 为“控制中心”）里手动关闭。FuseBar 在圆环和面板中显示这些状态，但不会替你修改设置。[如果你想管理其他应用的图标](https://fusebar.clothpath.com/zh/fusebar-vs-bartender/)

### FuseBar 收费吗？

免费。没有账号、广告、订阅和内购，从 GitHub Releases 下载即可。

### FuseBar 能隐藏其他菜单栏图标吗？

不能。FuseBar 从不隐藏、移动或修改其他应用的图标。重复的系统图标可以在系统设置里手动隐藏。

### FuseBar 和 Bartender 有什么区别？

Bartender 管理你现有的菜单栏图标；FuseBar 把系统状态和常用操作收进自己的面板，不碰别的图标。[查看对比](https://fusebar.clothpath.com/zh/fusebar-vs-bartender/)。

### FuseBar 可以代替 Caffeine 吗？

如果只是要屏幕常亮、Mac 不睡眠，可以：保持唤醒支持不限时、1 或 5 小时，或直到设定时刻，Mac 过热时自动停止。

### 为什么 FuseBar 会请求定位权限？

只因为 macOS 要求有此权限才能显示 Wi-Fi 网络名称、扫描附近网络。这项权限可选，FuseBar 从不获取地理坐标。

### 合上屏幕后 Mac 还能保持唤醒吗？

不能。即使保持唤醒正在运行，合上屏幕后 Mac 仍会睡眠。

### 支持哪些 Mac 和 macOS 版本？

macOS 14 或更高版本，Apple 芯片和 Intel 机型都支持。

### FuseBar 会收集数据吗？

不会。FuseBar 应用没有统计埋点，也没有开发者服务器；偏好和最近使用记录只留在你的 Mac 上。[阅读隐私政策](https://fusebar.clothpath.com/zh/privacy/)。

### FuseBar 是开源软件吗？

不是。源码在 [GitHub](https://github.com/huanglizhuo/FuseBar) 上公开，任何人都可以阅读，但仓库里没有许可证文件，因此没有授予开源许可证通常给予的权利，例如复用或再分发代码。

### FuseBar 上架 Mac App Store 了吗？

没有。Mac App Store 上没有 FuseBar，请从 [GitHub Releases](https://github.com/huanglizhuo/FuseBar/releases) 下载。发布的版本使用 Developer ID 签名并经过 Apple 公证。

### FuseBar 支持 macOS 26 Tahoe 吗？

支持。FuseBar 就是在 macOS 26 Tahoe 上开发和测试的，最低支持 macOS 14。

### FuseBar 和 Raycast、控制中心有什么区别？

有些功能相近，但 FuseBar 的核心是菜单栏上的一颗圆环：电量、网络和音量一眼可见，点开是状态与操作面板，搜索框可以打开应用、切换设备。[Raycast](https://www.raycast.com/) 是可以用扩展增加功能的启动器。[控制中心](https://support.apple.com/guide/mac-help/mchl50f94f8f/mac)是 macOS 自带的功能，用来快速访问隔空投送、Wi-Fi、专注模式等设置。

### 怎么卸载 FuseBar？

先在 FuseBar 的设置中关闭“登录时启动”，点面板里的电源按钮退出，再把“应用程序”中的 FuseBar 移到废纸篓。如果连保存的设置也要删除，在访达中选择“前往 → 前往文件夹”，打开 `~/Library/Preferences`，把 `com.clothpath.fusebar.plist` 移到废纸篓。如果用过 1.7.0 之前的版本，还要把 `~/Library/Containers` 中 FuseBar 的文件夹（`com.clothpath.fusebar`）移到废纸篓。你添加过的文件和项目目录不受影响。如果之前手动隐藏过系统图标或开启过 Dock 自动隐藏，请在系统设置中改回。

## 在 Mac 上安装 FuseBar

下载，移动，打开。通用架构构建，已签名并经公证。源码和历史版本在 GitHub 公开。

1. 下载 — 从 GitHub Releases 下载最新 ZIP，解压后把 FuseBar 移到“应用程序”文件夹。覆盖前先退出旧版本。
2. 点开圆环 — 打开 FuseBar，点击菜单栏上的圆环。它不占用 Dock 图标，首次使用引导会说明各部分的作用。
3. 收起多余图标 — 在“系统设置 → 菜单栏”中手动隐藏重复的系统图标；需要完整屏幕高度时，再开启 Dock 自动隐藏。

[下载最新版本](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip) [发布说明与校验和 ↗](https://github.com/huanglizhuo/FuseBar/releases)
