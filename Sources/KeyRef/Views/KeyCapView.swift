import SwiftUI

struct KeyCapView: View {
    let key: String

    private var displayKey: String {
        switch key.lowercased() {
        case "cmd", "command": return "\u{2318}"
        case "ctrl", "control": return "\u{2303}"
        case "alt", "opt", "option": return "\u{2325}"
        case "shift": return "\u{21E7}"
        case "enter", "return": return "\u{23CE}"
        case "tab": return "\u{21E5}"
        case "esc", "escape": return "\u{238B}"
        case "backspace", "delete": return "\u{232B}"
        case "space": return "\u{2423}"
        case "up": return "\u{2191}"
        case "down": return "\u{2193}"
        case "left": return "\u{2190}"
        case "right": return "\u{2192}"
        default: return key
        }
    }

    var body: some View {
        Text(displayKey)
            .font(.system(size: 12, design: .monospaced))
            .fontWeight(.medium)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(
                RoundedRectangle(cornerRadius: 5)
                    .fill(.quaternary)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .strokeBorder(.tertiary, lineWidth: 0.5)
            )
    }
}
