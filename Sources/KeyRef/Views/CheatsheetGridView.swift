import SwiftUI

struct CheatsheetGridView: View {
    @Bindable var store: KeybindingsStore

    private let columns = [GridItem(.adaptive(minimum: 200), spacing: 12)]

    var body: some View {
        ScrollView {
            if let groups = store.activeProfile?.cheatsheet, !groups.isEmpty {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(groups) { group in
                        CheatsheetCard(group: group) {
                            store.selectedCategoryId = group.id
                        }
                    }
                }
                .padding(16)
            } else {
                BindingListView(store: store)
            }
        }
    }
}

private struct CheatsheetCard: View {
    let group: CheatsheetGroup
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: group.icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(group.name)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Spacer()
            }

            VStack(alignment: .leading, spacing: 4) {
                ForEach(group.bindings) { binding in
                    HStack(spacing: 8) {
                        HStack(spacing: 3) {
                            ForEach(Array(binding.keys.enumerated()), id: \.offset) { _, key in
                                CompactKeyCap(key: key)
                            }
                        }
                        .frame(minWidth: 60, alignment: .leading)

                        Text(binding.description)
                            .font(.system(size: 11))
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        Spacer()
                    }
                }
            }
        }
        .padding(10)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}

private struct CompactKeyCap: View {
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
            .font(.system(size: 10, design: .monospaced))
            .fontWeight(.medium)
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(.quaternary)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(.tertiary, lineWidth: 0.5)
            )
    }
}
