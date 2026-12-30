Canonical: https://fusebar.clothpath.com/zh/switch-audio-output-mac/

更新日期：2026-12-30

# Mac 怎么切换声音输出设备

作者：[Huang Lizhuo](https://github.com/huanglizhuo) · 更新于 2026 年 12 月 30 日

**简短回答**：点菜单栏的“控制中心”，点“声音”，选择设备即可；也可以到“系统设置 > 声音 > 输出”里选。免费的菜单栏应用 FuseBar 还会列出已配对但尚未连接的蓝牙耳机，点一下就完成连接和切换。

## 在控制中心里切换

1. 点击菜单栏上的“控制中心”图标。
2. 点“声音”。
3. 在列表里选择输出设备，例如你的 AirPods。

想让声音图标常驻菜单栏，打开“系统设置 > 菜单栏”（较早的 macOS 版本是“控制中心”），将“声音”设为始终显示或仅在使用时显示。

## 在系统设置里切换

打开苹果菜单 >“系统设置”>“声音”，点“输出”，选择设备。列表包括内置扬声器、接在耳机孔上的设备、USB 扬声器和隔空播放设备。蓝牙耳机没出现时，可以先到“系统设置 > 蓝牙”里连接。

## 用 FuseBar 切换

1. 点击 FuseBar 圆环，打开“声音”这一行。
2. 在“输出设备”下选择一项。已配对但未连接的蓝牙音频设备会显示“连接”按钮。
3. FuseBar 先连接设备，等 macOS 提供该声音输出，再切换过去，过程中会显示当前进度。

![FuseBar 面板与列出输出设备的“声音”侧边菜单（示例数据）](https://fusebar.clothpath.com/assets/img/side-sound-zh.webp)

“声音”侧边菜单（示例数据）。

最近用过的设备排在前面，菜单打开期间行的位置不变。蓝牙权限在 FuseBar 中是可选的，但不授权就无法列出未连接的已配对设备。

## 打字切换

在 FuseBar 搜索框里输入设备名的一部分。每条声音结果都写明按回车会做什么：“切换输出”“连接输出”或“当前输出”。在 FuseBar 设置里录制一个快速打开快捷键，整个过程就可以只用键盘完成。

## 限制

- FuseBar 切换的是媒体播放输出，系统提示音仍使用原来的设置。
- 部分外接设备不支持软件调节音量，滑块会不可用，需要在设备上调节。
- 耳机须事先与 Mac 配对，并且已开机、在附近。
- FuseBar 需要 macOS 14 或更高版本。

## 系统自带方式与 FuseBar

| 要做的事 | macOS | FuseBar |
| --- | --- | --- |
| 切换到可用的输出 | 控制中心或声音设置 | “声音”菜单或搜索 |
| 已配对但未连接的耳机 | 先在蓝牙设置或控制中心连接，再确认输出 | 点一下或按一次回车 |
| 是否需要安装 | 不需要 | 需要，免费应用 |

## 常见问题

### 怎么把 Mac 的声音切到 AirPods？

点菜单栏的“控制中心”，再点“声音”，选择你的 AirPods。如果已配对但没出现，到“系统设置 > 蓝牙”里连接，或在 FuseBar 的“声音”菜单里直接点它。

### 能用键盘切换 Mac 的声音输出吗？

用 FuseBar 可以：按下快速打开快捷键，输入设备名，再按回车。快捷键需要自己录制，默认没有设置。

### 为什么 Mac 的音量滑块是灰色的？

部分输出设备不支持软件控制音量，请用设备自身的旋钮或按键调节。FuseBar 会在滑块下方给出提示。

### 在 FuseBar 里切换后，系统提示音也会跟着换吗？

不会。它只切换媒体播放输出，提示音保持原来的设置。

## 资料来源

macOS 步骤于 2026-12-30 对照 Apple 官方页面核对。

- [Apple：将 AirPods 与 Mac 搭配使用](https://support.apple.com/zh-cn/108786)
- [Apple：在 Mac 上更改声音输出设置](https://support.apple.com/zh-cn/guide/mac-help/mchlp2256/mac)
- [Apple：调高或调低 Mac 音量（英文）](https://support.apple.com/guide/mac-help/mchl1f98810b/mac)
- [Apple：将蓝牙设备与 Mac 连接（英文）](https://support.apple.com/guide/mac-help/blth1004/mac)

[下载 FuseBar（macOS）](https://github.com/huanglizhuo/FuseBar/releases/download/v1.6.3/FuseBar-1.6.3-macOS.zip)

## 相关页面

- [让 Mac 不睡眠](https://fusebar.clothpath.com/zh/keep-mac-awake/)
- [不用程序坞切换应用](https://fusebar.clothpath.com/zh/switch-apps-without-dock/)
- [打字打开应用](https://fusebar.clothpath.com/zh/open-mac-apps-by-typing/)
- [FuseBar 和 Bartender 对比](https://fusebar.clothpath.com/zh/fusebar-vs-bartender/)
- [FuseBar 首页](https://fusebar.clothpath.com/zh/)
