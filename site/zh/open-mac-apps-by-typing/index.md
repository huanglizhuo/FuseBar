Canonical: https://fusebar.clothpath.com/zh/open-mac-apps-by-typing/

更新日期：2026-12-30

# Mac 怎么打字打开应用

作者：[Huang Lizhuo](https://github.com/huanglizhuo) · 更新于 2026 年 12 月 30 日

**简短回答**：按 Command-空格键打开“聚焦”，输入应用名称后按回车。如果用免费的菜单栏应用 FuseBar，先录制一个快速打开快捷键，之后输入名称、首字母（如 “vsc”）或拼音（如用 “wx” 找微信），按回车即可。

## 用系统自带的聚焦

1. 按 Command-空格键。
2. 输入应用名称。
3. 按回车打开结果，用方向键选择其他项。

“聚焦”是 macOS 自带功能，还能查找文件、邮件和信息。如果你装了多个输入法，按 Command-空格键变成了切换输入源，可以在“系统设置”里修改冲突的快捷键。

## 用 FuseBar 搜索

1. 在首次使用引导或“设置 > 通用”里录制快速打开快捷键。
2. 按下快捷键，面板打开并聚焦搜索框；点菜单栏圆环打开也可以。
3. 输入内容，用 ↑ ↓ 选择，按回车执行。拼音输入法组字过程中这几个键同样有效。Esc 关闭面板。

![FuseBar 搜索结果：声音输出和蓝牙设备，并标明各自动作（示例数据）](https://fusebar.clothpath.com/assets/img/search-zh.webp)

同一个搜索框也能找设备（示例数据）。

运行中和已安装的应用出现在同一个结果列表里，所以同一套操作既能切换到已打开的应用，也能启动还没打开的应用。匹配程度相同时，运行中的应用按最近使用排序。也可以直接点击结果；列表中的设备等其他条目会标明选中后执行什么动作。

## 名称是怎么匹配的

- 名称中的任意一段都能匹配，完全相同和开头匹配排在前面。
- 由多个单词组成的名称可用首字母：“vsc” 找到 Visual Studio Code。
- 中文名称支持全拼和拼音首字母：“weixin” 或 “wx” 找到微信。
- 也匹配磁盘上的文件名，所以界面是中文时，输入 Terminal 也能找到“终端”。

## 能搜什么，不能搜什么

| 要找的内容 | FuseBar 搜索 |
| --- | --- |
| 应用 | 运行中的应用，以及 /Applications、/System/Applications、个人“应用程序”文件夹及其下一级子文件夹中的应用 |
| 设备 | 声音输出、已配对的蓝牙设备、输入源 |
| 设置与操作 | 部分系统设置页面、保持唤醒和 FuseBar 自身的操作 |
| 文件和项目 | 仅限你添加到 FuseBar 的文件、文件夹和项目 |
| 文件内容、网页、计算 | 不支持；找文件请用“聚焦” |

不支持纠错，也不支持跳字母的模糊匹配；应用目录只在搜索时按需刷新。FuseBar 免费，需要 macOS 14 或更高版本。

## 常见问题

### Mac 怎么只用键盘打开应用？

按 Command-空格键，输入名称后按回车。用 FuseBar 时，改按你录制的快速打开快捷键。

### FuseBar 能用拼音首字母找中文应用吗？

可以，全拼和首字母都行，输入 `weixin` 或 `wx` 都能找到微信。

### FuseBar 能搜索文件内容吗？

不能。它只匹配你添加进去的文件和文件夹名称，不读取内容，也不索引整个磁盘。这类需求请用“聚焦”。

### 为什么 FuseBar 搜不到某个应用？

多半是它没有在运行，并且装在 FuseBar 读取的“应用程序”文件夹之外，或者放在超过一层的子文件夹里。

## 资料来源

“聚焦”相关步骤于 2026-12-30 对照 Apple 官方页面核对。

- [Apple：通过“聚焦”查找所需内容](https://support.apple.com/zh-cn/guide/mac-help/mchlp1008/mac)
- [Apple：Mac 键盘快捷键](https://support.apple.com/zh-cn/102650)

[下载 FuseBar（macOS）](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip)

## 相关页面

- [让 Mac 不睡眠](https://fusebar.clothpath.com/zh/keep-mac-awake/)
- [切换声音输出](https://fusebar.clothpath.com/zh/switch-audio-output-mac/)
- [不用程序坞切换应用](https://fusebar.clothpath.com/zh/switch-apps-without-dock/)
- [FuseBar 和 Bartender 对比](https://fusebar.clothpath.com/zh/fusebar-vs-bartender/)
- [FuseBar 首页](https://fusebar.clothpath.com/zh/)
