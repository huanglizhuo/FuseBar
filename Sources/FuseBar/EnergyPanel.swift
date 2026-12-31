import SwiftUI

struct EnergyPanel: View {
    @ObservedObject var shelf: ApplicationShelf
    let isSubmenu: Bool
    let confirmForceQuit: (ShelfApplication) -> Void
    @StateObject private var monitor: EnergyMonitor
    @State private var apps: [EnergyApp] = []
    @State private var advice: [EnergyAdvice] = []
    @State private var expanded: String?
    @State private var hovering = false
    @State private var error: String?

    init(shelf: ApplicationShelf, preview: Bool = false, isSubmenu: Bool = false, monitor: EnergyMonitor? = nil,
         confirmForceQuit: @escaping (ShelfApplication) -> Void = { _ in }) {
        self.shelf = shelf
        self.isSubmenu = isSubmenu
        self.confirmForceQuit = confirmForceQuit
        _monitor = StateObject(wrappedValue: monitor ?? EnergyMonitor(preview: preview))
        let reading = preview ? EnergyReading.preview : EnergyReading()
        _apps = State(initialValue: Array(reading.apps.prefix(Self.limit)))
        _advice = State(initialValue: Array(EnergyModel.advice(reading, frontmostID: nil).prefix(Self.adviceLimit)))
    }

    private static let limit = 8
    private static let adviceLimit = 3
    private static let rowHeight: CGFloat = 34
    private static let processHeight: CGFloat = 26
    private static let processLimit = 6
    private var measuresEnergy: Bool { monitor.reading?.measuresEnergy ?? true }

    static func watts(_ value: Double) -> String {
        value >= 9.95 ? String(format: "%.0f W", locale: L10n.locale, value)
            : value >= 0.05 ? String(format: "%.1f W", locale: L10n.locale, value) : "< " + String(format: "%.1f W", locale: L10n.locale, 0.1)
    }
    private func text(_ usage: EnergyUsage) -> String {
        measuresEnergy ? Self.watts(usage.watts) : "\(Int((usage.cores * 100).rounded()))%"
    }

    var body: some View {
        VStack(spacing: 0) {
            SystemMenuHeader(title: L("能耗"), closesSubmenu: isSubmenu) { EmptyView() }
            total
            Divider()
            VStack(alignment: .leading, spacing: 0) {
                caption(measuresEnergy ? L("App 的 CPU 能耗 · 近 1 分钟平均") : L("App 的 CPU 占用（估算）· 近 1 分钟平均"))
                if let error { MenuNotice(text: error, error: true) }
                if apps.isEmpty {
                    HStack(spacing: 8) {
                        ProgressView().controlSize(.small)
                        Text(L("正在测量…")).font(.system(size: 12)).foregroundStyle(.secondary)
                    }.frame(maxWidth: .infinity).padding(.vertical, 18)
                } else {
                    ScrollView { VStack(spacing: 0) { ForEach(apps, content: row) }.padding(.horizontal, 8) }
                        .frame(height: min(listHeight, 380))
                }
                suggestions
            }
            .onHover { hovering = $0 }
            Text(L("只统计 CPU。屏幕和图形处理器的耗电无法分摊到 App；系统和其他用户的进程无法读取。"))
                .font(.system(size: 10.5)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 12)
        }
        .task { await monitor.run() }
        .onReceive(monitor.$reading) { if let reading = $0 { show(reading) } }
    }

    /// Values always update; while the pointer is over the panel, rows stay put so a click cannot land on a different app.
    private func show(_ reading: EnergyReading) {
        apps = EnergyModel.steady(reading.apps, keeping: hovering ? apps.map(\.id) : [], limit: Self.limit)
        let next = EnergyModel.advice(reading, frontmostID: shelf.frontmostID)
        let alive = Set(reading.apps.map(\.id))
        let kept = hovering ? advice.filter { old in alive.contains(old.app.id) && !next.contains { $0.id == old.id } } : []
        advice = EnergyModel.steady(next + kept, keeping: hovering ? advice.map(\.id) : [], limit: Self.adviceLimit)
    }

    private var total: some View {
        let watts = monitor.reading?.systemWatts
        return VStack(alignment: .leading, spacing: 2) {
            Text(watts.map(Self.watts) ?? (monitor.reading == nil ? "…" : L("整机功耗未知")))
                .font(.system(size: 20, weight: .semibold)).monospacedDigit()
            if watts != nil || monitor.reading == nil {
                Text(L("整机功耗 · 约每分钟更新")).font(.system(size: 12)).foregroundStyle(.secondary)
            } else {
                Text(L("这台 Mac 没有提供整机功耗读数。")).font(.system(size: 12)).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 16).padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }

    private func caption(_ text: String) -> some View {
        Text(text).font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 4)
    }

    private var listHeight: CGFloat {
        CGFloat(apps.count) * Self.rowHeight + (apps.first { $0.id == expanded }.map(expandedHeight) ?? 0)
    }
    private func expandedHeight(_ app: EnergyApp) -> CGFloat {
        let extra = (app.processes.count > Self.processLimit ? 1 : 0) + (app.application == nil ? 0 : 1)
        return CGFloat(min(app.processes.count, Self.processLimit) + extra) * Self.processHeight
    }

    private func row(_ app: EnergyApp) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                MenuListRow(action: { expanded = expanded == app.id ? nil : app.id }, verticalPadding: 0,
                            leading: { icon(app) },
                            title: { Text(app.name).font(.system(size: 13)).lineLimit(1).truncationMode(.tail) },
                            trailing: {
                                HStack(spacing: 6) {
                                    Text(text(app.usage)).font(.system(size: 12)).monospacedDigit().foregroundStyle(.secondary)
                                    Image(systemName: expanded == app.id ? "chevron.down" : "chevron.right")
                                        .font(.system(size: 9, weight: .semibold)).foregroundStyle(.secondary).frame(width: 10)
                                }.frame(height: Self.rowHeight)
                            })
                    .accessibilityLabel(app.name + ", " + text(app.usage))
                    .accessibilityHint(expanded == app.id ? L("收起进程") : L("显示进程"))
                if let target = app.application {
                    endButton(L("退出“%@”", app.name)) { quit(target) }
                } else { Color.clear.frame(width: 24, height: 24) }
            }.frame(height: Self.rowHeight)
            if expanded == app.id { processes(app) }
        }
    }

    @ViewBuilder private func icon(_ app: EnergyApp) -> some View {
        if let url = app.bundleURL { ApplicationIcon(url: url).frame(width: 20, height: 20).accessibilityHidden(true) }
        else { Image(systemName: "terminal").font(.system(size: 13)).foregroundStyle(.secondary).frame(width: 20, height: 20).accessibilityHidden(true) }
    }

    private func processes(_ app: EnergyApp) -> some View {
        VStack(spacing: 0) {
            ForEach(app.processes.prefix(Self.processLimit)) { process in
                HStack(spacing: 6) {
                    Text(process.name).lineLimit(1).truncationMode(.middle)
                    Spacer(minLength: 4)
                    Text(text(process.usage)).monospacedDigit()
                    if process.isCommand { endButton(L("结束进程“%@”", process.name)) { end(process) } }
                    else { Color.clear.frame(width: 24, height: 24) }
                }
                .frame(height: Self.processHeight)
                .help(process.path + " · PID \(process.id.pid)")
            }
            if app.processes.count > Self.processLimit {
                Text(L("另有 %@ 个进程", String(app.processes.count - Self.processLimit)))
                    .frame(maxWidth: .infinity, alignment: .leading).frame(height: Self.processHeight)
            }
            if let target = app.application {
                Button(L("强制退出…")) { confirmForceQuit(target) }.buttonStyle(.link)
                    .frame(maxWidth: .infinity, alignment: .leading).frame(height: Self.processHeight)
            }
        }.font(.system(size: 11)).foregroundStyle(.secondary).padding(.leading, 38)
    }

    private func endButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "xmark.circle").font(.system(size: 12)).foregroundStyle(.secondary).frame(width: 24, height: 24)
        }.buttonStyle(MenuButtonStyle()).help(title).accessibilityLabel(title)
    }

    @ViewBuilder private var suggestions: some View {
        if !apps.isEmpty {
            caption(L("建议"))
            VStack(alignment: .leading, spacing: 8) {
                ForEach(advice) { item in
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(item.process.map { $0.name + " · " + item.app.name } ?? item.app.name)
                                .font(.system(size: 12, weight: .medium)).lineLimit(1).truncationMode(.middle)
                            Text(item.awakeReason.map { $0.isEmpty ? L("正在阻止 Mac 睡眠") : L("正在阻止 Mac 睡眠：%@", $0) } ?? L("持续高耗能"))
                                .font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(2)
                        }
                        Spacer(minLength: 4)
                        if let process = item.process {
                            Button(L("结束…")) { end(process) }.accessibilityLabel(L("结束进程“%@”", process.name))
                        } else if let target = item.app.application {
                            Button(L("退出")) { quit(target) }.accessibilityLabel(L("退出“%@”", item.app.name))
                        }
                    }.buttonStyle(.bordered).controlSize(.small)
                }
                if advice.isEmpty {
                    Text((monitor.reading?.observed ?? 0) < EnergyModel.adviceDelay ? L("再观察片刻，才能判断是否持续高耗能。") : L("没有需要处理的 App。"))
                        .font(.system(size: 11)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
            }.padding(.horizontal, 16).padding(.bottom, 4)
        }
    }

    private func quit(_ app: ShelfApplication) { error = shelf.terminate(app) }

    private func end(_ process: EnergyProcess) {
        guard confirmDestructive(title: L("结束进程“%@”？", process.name),
                                 detail: L("它正在做的工作会中断，未保存的进度可能会丢失。"), action: L("结束")) else { return }
        error = EnergySampler.end(process)
    }
}

/// Cancel is the default; the destructive action requires an explicit click.
@MainActor
func confirmDestructive(title: String, detail: String, action: String,
                        runAlert: ((NSAlert) -> NSApplication.ModalResponse)? = nil) -> Bool {
    let alert = NSAlert()
    alert.alertStyle = .warning
    alert.messageText = title
    alert.informativeText = detail
    alert.addButton(withTitle: L("取消"))
    alert.addButton(withTitle: action)
    alert.buttons[1].keyEquivalent = ""
    alert.window.defaultButtonCell = alert.buttons[0].cell as? NSButtonCell
    return (runAlert ?? { SystemPanelPresentation.shared.run($0) })(alert) == .alertSecondButtonReturn
}
