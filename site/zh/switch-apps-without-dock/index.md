Canonical: https://fusebar.clothpath.com/zh/switch-apps-without-dock/

更新日期：2026-12-30

# 隐藏程序坞后怎么切换应用

作者：[Huang Lizhuo](https://github.com/huanglizhuo) · 更新于 2026 年 12 月 30 日

**简短回答**：在“系统设置 > 桌面与程序坞”中开启“自动显示和隐藏程序坞”，然后用 Command-Tab 在已打开的应用间切换，用 Command-空格键打开“聚焦”启动任意应用。FuseBar 还能在菜单栏面板里提供一排可点击、带编号的运行中应用。

## 先把程序坞藏起来

1. 打开苹果菜单 >“系统设置”>“桌面与程序坞”。
2. 开启“自动显示和隐藏程序坞”。

把指针移到程序坞所在的屏幕边缘，它会重新出现；这个选项随时可以关掉。FuseBar 从不修改程序坞设置，应用里的“Dock 自动隐藏设置”链接只是帮你打开这个页面。

## 用 macOS 自带的方式

- **Command-Tab**：在打开的应用之间切换到下一个最近使用的应用。
- **Command-`**（多数键盘上位于 Tab 上方）：在当前应用的多个窗口间切换。
- **Command-空格键**：打开“聚焦”，输入应用名称后按回车。

对很多人来说这几个快捷键已经够用，不需要装任何东西。

## 在 FuseBar 里查看运行中的应用

1. 点击菜单栏上的 FuseBar 圆环。搜索框上方最多显示 12 个运行中的应用，最近用过的排在前面；打开面板前所在的应用排在最后一格。
2. 点击图标，或按 ⌘1–⌘9；按住 Command 可看到编号。面板保持打开，方便连续切换，按 Esc 关闭。
3. 右键点图标可以隐藏或显示应用、退出、在 Finder 中显示，或在确认后强制退出。
4. 在“设置 > 通用”里录制快速打开快捷键，在任何应用里按下即可打开面板并聚焦搜索框。

## 编码布局

如果藏起程序坞是为了给编辑器腾地方，可以在 FuseBar 设置中开启“编码布局：优先显示应用和项目”。状态缩成一排图标，下方的项目区提供当前项目的目录、预览地址和仓库按钮。

![FuseBar 编码布局：运行中的应用、状态图标和项目入口（示例数据）](https://fusebar.clothpath.com/assets/img/coding-zh.webp)

编码布局（示例数据）。

## FuseBar 代替不了的部分

FuseBar 切换的是应用，不是单个窗口，也不显示程序坞上的未读角标和固定的文件夹。⌘1–⌘9 在面板打开时有效。它不会隐藏其他应用的菜单栏图标，需要 macOS 14 或更高版本。

## 几种方式对比

| 方式 | 适合 | 是否安装 |
| --- | --- | --- |
| Command-Tab | 跳回刚用过的应用 | 系统自带 |
| 聚焦 | 按名称打开任意应用 | 系统自带 |
| FuseBar | 看到运行中的应用，点击或按编号切换 | 免费应用 |

## 常见问题

### 程序坞隐藏后，怎么看打开了哪些应用？

按住 Command 再按 Tab，会出现应用切换器。FuseBar 面板里也会列出运行中的应用。

### FuseBar 会帮我隐藏程序坞吗？

不会。自动隐藏需要你自己在“系统设置”里开启，FuseBar 从不修改程序坞设置。

### 怎么让程序坞恢复常驻？

在“系统设置 > 桌面与程序坞”中关闭“自动显示和隐藏程序坞”。

### FuseBar 切换应用的快捷键是什么？

面板打开时，⌘1–⌘9 对应运行中应用栏的前九个。打开面板的快捷键没有默认值，需要自己录制。

## 资料来源

macOS 步骤和快捷键于 2026-12-30 对照 Apple 官方页面核对。

- [Apple：在 Mac 上更改“桌面与程序坞”设置](https://support.apple.com/zh-cn/guide/mac-help/mchlp1119/mac)
- [Apple：Mac 键盘快捷键](https://support.apple.com/zh-cn/102650)
- [Apple：在 Mac 上打开 App](https://support.apple.com/zh-cn/guide/mac-help/mchlp1014/mac)

[下载 FuseBar（macOS）](https://github.com/huanglizhuo/FuseBar/releases/download/v1.6.3/FuseBar-1.6.3-macOS.zip)

## 相关页面

- [让 Mac 不睡眠](https://fusebar.clothpath.com/zh/keep-mac-awake/)
- [切换声音输出](https://fusebar.clothpath.com/zh/switch-audio-output-mac/)
- [打字打开应用](https://fusebar.clothpath.com/zh/open-mac-apps-by-typing/)
- [FuseBar 和 Bartender 对比](https://fusebar.clothpath.com/zh/fusebar-vs-bartender/)
- [FuseBar 首页](https://fusebar.clothpath.com/zh/)
