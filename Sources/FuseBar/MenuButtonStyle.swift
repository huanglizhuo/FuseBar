import SwiftUI

/// Native semantic colors, with a shared hover/pressed/selected treatment.
struct MenuButtonStyle: ButtonStyle {
    var selected = false
    var inset: CGFloat = 0
    func makeBody(configuration: Configuration) -> some View {
        MenuButtonBody(configuration: configuration, selected: selected, inset: inset)
    }
}

private struct MenuButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let selected: Bool
    let inset: CGFloat
    @Environment(\.isEnabled) private var enabled
    @Environment(\.isFocused) private var focused
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hovered = false

    private var fillColor: Color {
        if selected { return Color.accentColor.opacity(0.12) }
        guard enabled else { return .clear }
        if configuration.isPressed { return Color.primary.opacity(0.12) }
        return hovered ? Color.primary.opacity(0.06) : .clear
    }

    private var strokeColor: Color {
        if focused { return Color.accentColor.opacity(0.95) }
        return selected ? Color.accentColor.opacity(0.22) : .clear
    }

    var body: some View {
        configuration.label.padding(inset)
            .background(RoundedRectangle(cornerRadius: 6).fill(fillColor))
            .overlay {
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(strokeColor, lineWidth: focused ? 1.5 : 1)
            }
            .opacity(enabled ? 1 : 0.45)
            .onHover { hovered = $0 }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: hovered)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: configuration.isPressed)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: focused)
    }
}
