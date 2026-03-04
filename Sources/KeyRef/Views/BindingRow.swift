import SwiftUI

struct BindingRow: View {
    let binding: Keybinding
    let matchResult: FuzzyMatchResult?
    let searchText: String

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 4) {
                ForEach(Array(binding.keys.enumerated()), id: \.offset) { _, key in
                    KeyCapView(key: key)
                }
            }
            .frame(minWidth: 140, alignment: .leading)

            descriptionText

            Spacer()
        }
        .padding(.vertical, 2)
    }

    private var descriptionText: Text {
        guard !searchText.isEmpty,
              let descMatch = FuzzyMatch.match(pattern: searchText, in: binding.description)
        else {
            return Text(binding.description)
                .font(.system(size: 13))
        }

        let matchSet = Set(descMatch.matchedIndices)
        let desc = binding.description

        var parts: [(String, Bool)] = []
        for (i, char) in desc.enumerated() {
            let highlighted = matchSet.contains(i)
            if let last = parts.last, last.1 == highlighted {
                parts[parts.count - 1].0.append(char)
            } else {
                parts.append((String(char), highlighted))
            }
        }

        var result = Text("")
        for (str, isMatch) in parts {
            let t = Text(str)
            if isMatch {
                result = result + t.foregroundColor(.accentColor).bold()
            } else {
                result = result + t
            }
        }
        return result.font(.system(size: 13))
    }
}
