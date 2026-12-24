import SwiftUI

struct SystemMenuHeader<Trailing: View>: View {
    let title: String
    var closesSubmenu = false
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Text(title).font(.system(size: 14, weight: .semibold))
                Spacer(minLength: 8)
                trailing()
                if closesSubmenu {
                    Button { SideSubmenu.shared.close(restoreParent: true) } label: {
                        Image(systemName: "xmark").font(.system(size: 10, weight: .semibold))
                            .frame(width: 24, height: 24)
                    }.buttonStyle(MenuButtonStyle())
                        .help(L("关闭子菜单")).accessibilityLabel(L("关闭子菜单"))
                }
            }.padding(.horizontal, 16).padding(.vertical, 11)
            Divider()
        }
    }
}

struct SystemMenuFooter: View {
    let title: String
    let destination: SettingsDestination
    var body: some View {
        VStack(spacing: 0) {
            Divider()
            Button { destination.open() } label: {
                HStack(spacing: 8) {
                    Text(title)
                    Spacer(minLength: 8)
                    Image(systemName: "arrow.up.forward").font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.secondary).accessibilityHidden(true)
                }.font(.system(size: 12)).padding(.horizontal, 12).padding(.vertical, 10)
                    .contentShape(Rectangle())
            }.buttonStyle(MenuButtonStyle()).padding(.horizontal, 6).padding(.vertical, 6)
        }
    }
}

struct DeviceMenuIcon: View {
    let symbol: String
    var selected = false
    var body: some View {
        StatusIcon(name: symbol, size: 15, weight: .medium)
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(selected ? Color.accentColor : Color.primary)
            .frame(width: 28, height: 28)
            .background(selected ? Color.accentColor.opacity(0.12) : Color.primary.opacity(0.06), in: Circle())
            .accessibilityHidden(true)
    }
}

struct MenuNotice: View {
    let text: String
    var error = false
    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            if error {
                Image(systemName: "exclamationmark.circle.fill")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.red)
                    .padding(.top, 1)
                    .accessibilityHidden(true)
            }
            Text(text).fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(error ? Color.primary : Color.secondary)
        }.font(.caption)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16).padding(.vertical, 8)
    }
}

/// Circular refresh action shown beside a panel list header.
struct MenuRefreshButton: View {
    let title: String
    var disabled = false
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.clockwise").font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 24, height: 24)
        }.buttonStyle(MenuButtonStyle())
            .help(title).accessibilityLabel(title)
            .disabled(disabled)
    }
}

/// Standard shape of a selectable row inside a panel list: a leading slot, a
/// flexible title, trailing state, and the shared paddings and hit area.
struct MenuListRow<Leading: View, Title: View, Trailing: View>: View {
    let action: () -> Void
    var selected = false
    var disabled = false
    var verticalPadding: CGFloat = 6
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let title: () -> Title
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                leading()
                title()
                Spacer(minLength: 4)
                trailing()
            }.padding(.horizontal, 8).padding(.vertical, verticalPadding).contentShape(Rectangle())
        }.buttonStyle(MenuButtonStyle(selected: selected))
            .disabled(disabled)
    }
}

struct DeviceMenuList<Item: Identifiable, Row: View>: View {
    let items: [Item]
    let rowHeight: CGFloat
    let cap: CGFloat
    @ViewBuilder let row: (Item) -> Row

    var body: some View {
        ScrollView {
            VStack(spacing: 2) { ForEach(items, content: row) }
                .padding(.horizontal, 8)
        }.frame(height: menuListHeight(count: items.count, rowHeight: rowHeight, cap: cap))
    }
}

/// Height for a capped menu list: one row per item, never above `cap`.
func menuListHeight(count: Int, rowHeight: CGFloat, cap: CGFloat) -> CGFloat {
    min(CGFloat(max(1, count)) * rowHeight, cap)
}
