Canonical: https://fusebar.clothpath.com/zh/privacy/

更新日期：2026-12-31

# FuseBar 隐私政策

生效日期：2026 年 11 月 1 日。最后更新：2026-12-31。开发者：Huang Lizhuo。

FuseBar 是一款免费的 macOS 菜单栏工具，没有账号、广告、统计 SDK，也没有开发者运营的后端。FuseBar 不会收集你的电量、Wi-Fi、蓝牙、音频或位置信息，也不会将其发送给开发者或第三方。

## 在你的 Mac 上处理的信息

FuseBar 读取电量与充电状态（包括系统估算的剩余时间和低电量模式状态）、Wi-Fi 连接与信号状态以及声音输出状态，仅用于在本机显示。在设备支持时，它可以调节输出音量和静音，并选择默认的媒体输出设备。偏好设置通过 macOS UserDefaults 保存在本机。

蓝牙权限是可选的，用于显示已配对设备，并在你点击时连接或断开。FuseBar 不会扫描或配对设备。对于蓝牙音频设备，系统显示名称按设备标识精确匹配并缓存在本机偏好设置中，使改过名的耳机在断开时仍显示原名。该缓存只留在你的 Mac 上，设备从配对列表中消失后，对应条目会被删除。

定位权限是可选的，需要它是因为 macOS 限制了对 Wi-Fi 网络名称和扫描的访问。只有在你主动要求时才会扫描网络。你可以主动开关 Wi-Fi 或连接受支持的网络。Wi-Fi 密码只用于本次连接尝试，FuseBar 不保存，也不写入日志。FuseBar 不请求地理坐标，也不启动位置更新。拒绝可选权限后，其他状态功能照常可用。

FuseBar 显示正在运行的应用，不保存固定或收藏的应用。文件和文件夹快捷方式通过 macOS 文件选择器添加，其显示名称和安全作用域书签保存在你的 Mac 上；FuseBar 不上传它们的路径或内容。移除快捷方式不会删除原文件。

你可以在系统设置中撤销权限，在应用内或 macOS 设置中关闭登录时启动。FuseBar 不会自动隐藏其他菜单栏图标。

## 保持唤醒

保持唤醒只在会话运行期间持有一个标准的 macOS 空闲睡眠断言。它不安装辅助程序，不更改系统设置，所选时长保存在本机偏好设置中。`fusebar://awake/stop` 链接只能结束会话，没有任何链接可以开始会话。

## 外部链接与支持

打开支持、隐私政策或发布页链接会启动你的浏览器；FuseBar 不在后台检查更新。GitHub 和 Apple 按各自的隐私政策运营其服务。如果你联系支持或提交 GitHub issue，你主动提供的信息将用于回复你的请求。GitHub issue 是公开的，请不要填写密码或敏感个人信息。

## 编码工作区偏好

FuseBar 将可选的快捷键设置，以及你创建的项目名称、文件夹书签和预览/仓库网址保存在本机的应用偏好中。应用搜索按需读取常见的应用程序目录，不索引项目文件内容。统一搜索还会使用你主动添加的文件快捷方式和内置操作。匹配（包括中文名称的拼音匹配）在你的 Mac 上完成；不保存搜索词和搜索历史。打开保存的网址时会交给默认浏览器，由浏览器连接你配置的目标。项目条目不执行 shell 命令，也不启动开发服务器。项目还可以保存你为打开其文件夹所选应用的 bundle identifier。移除项目只删除 FuseBar 中的配置，不删除文件。

FuseBar 在本机读取已启用的键盘输入源、其名称和图标以及当前选择。你选择某个输入源时，它请求 macOS 切换。FuseBar 不读取按键、输入的文字或输入法候选词，也不发送输入源信息。

为了按最近使用排列应用，FuseBar 监听应用激活和启动事件，并在本机偏好中保存最多 100 个应用的 bundle identifier。它不保存窗口标题、文档内容或使用时长，也不上传这一排序。

## 声音连接

声音菜单可显示已配对音频设备，点击后尝试蓝牙连接并选择对应的本机媒体输出；不会自动断开耳机或操作键盘鼠标。

## 能耗面板与 App 沙盒（1.7.0 及以后版本）

能耗面板打开时，FuseBar 读取当前用户各进程的路径和 CPU 能耗、是否阻止睡眠（包括它们向 macOS 说明的原因），以及是否正在播放声音，不读取音频内容。这些数据只留在内存中，关闭面板即停止读取，不写入磁盘，也不上传。只有在你点击时，FuseBar 才会退出应用或结束进程。

从 1.7.0 起，FuseBar 不再使用 macOS 的 App 沙盒，因为沙盒会隐藏其他应用的能耗，也会阻止退出它们。FuseBar 自身仍不发起任何网络请求；定位和蓝牙仍是可选权限，用途如上文所述。1.7.0 首次启动时，会把旧沙盒容器中的 FuseBar 设置复制到标准偏好设置位置，原文件保留。

## 旧版本遗留数据

早期版本可能保存过固定应用的标识与书签（`pinnedApplications`、`applicationBookmarks`）以及最近使用过的菜单操作标识（`menuRecentActions`）。当前版本既不读取也不写入这些键；已有的值仅留在你 Mac 上的 FuseBar 本机偏好中。

## 诊断信息

“设置 → 诊断信息”显示用于反馈问题的状态与数量摘要，例如 Wi-Fi 是否已连接、启用了几个输入源。其中不含 Wi-Fi、设备、文件和项目名称，只说明是否存在最近一次错误；错误原文可能包含名称或路径，因此不附带。可处理的错误信息仍在应用内可见。只有点击“拷贝”时才会写入剪贴板，FuseBar 不会将其发送到任何地方。

## 关于本网站（2026 年 12 月 27 日）

本节只涉及网站 fusebar.clothpath.com，与应用无关。网站使用 Cloudflare Web Analytics 了解访问量和页面加载速度。该脚本会向 Cloudflare 上报访问的页面、来源链接、国家或地区、浏览器、操作系统、设备类型和加载耗时。[据 Cloudflare 说明](https://www.cloudflare.com/web-analytics/)，它不使用 Cookie 或本地存储，也不对访客做指纹识别。你在本站选择的语言只保存在你的浏览器中。

## 联系方式

联系 Huang Lizhuo： [lizhuo.huang@outlook.com](mailto:lizhuo.huang@outlook.com)，或使用 [GitHub Issues](https://github.com/huanglizhuo/FuseBar/issues)。

本政策如有变更，将在此发布并更新生效日期。

## 进一步了解 FuseBar

[功能、隐私与限制](https://fusebar.clothpath.com/zh/#details) · [关于 FuseBar 的常见问题](https://fusebar.clothpath.com/zh/#faq)

## 相关页面

- [让 Mac 不睡眠](https://fusebar.clothpath.com/zh/keep-mac-awake/)
- [切换声音输出](https://fusebar.clothpath.com/zh/switch-audio-output-mac/)
- [不用程序坞切换应用](https://fusebar.clothpath.com/zh/switch-apps-without-dock/)
- [打字打开应用](https://fusebar.clothpath.com/zh/open-mac-apps-by-typing/)
- [FuseBar 和 Bartender 对比](https://fusebar.clothpath.com/zh/fusebar-vs-bartender/)
- [FuseBar 首页](https://fusebar.clothpath.com/zh/)
