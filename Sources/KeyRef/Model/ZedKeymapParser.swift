import Foundation

enum ZedKeymapParser {
    private static let actionDescriptions: [String: String] = [
        "editor::ToggleComments": "Toggle line comment",
        "editor::MoveLineUp": "Move line up",
        "editor::MoveLineDown": "Move line down",
        "editor::DuplicateLine": "Duplicate line",
        "editor::DeleteLine": "Delete line",
        "editor::SelectAll": "Select all",
        "editor::Undo": "Undo",
        "editor::Redo": "Redo",
        "editor::Copy": "Copy",
        "editor::Cut": "Cut",
        "editor::Paste": "Paste",
        "editor::ToggleInlayHints": "Toggle inlay hints",
        "editor::GoToDefinition": "Go to definition",
        "editor::GoToTypeDefinition": "Go to type definition",
        "editor::GoToDeclaration": "Go to declaration",
        "editor::FindAllReferences": "Find all references",
        "editor::Rename": "Rename symbol",
        "editor::Format": "Format document",
        "editor::ToggleSoftWrap": "Toggle soft wrap",
        "editor::FoldAll": "Fold all",
        "editor::UnfoldAll": "Unfold all",
        "editor::Fold": "Fold region",
        "editor::Unfold": "Unfold region",
        "editor::SelectLargerSyntaxNode": "Select larger syntax node",
        "editor::SelectSmallerSyntaxNode": "Select smaller syntax node",
        "editor::MoveToBeginningOfLine": "Move to beginning of line",
        "editor::MoveToEndOfLine": "Move to end of line",
        "editor::AddSelectionAbove": "Add cursor above",
        "editor::AddSelectionBelow": "Add cursor below",
        "editor::SelectNext": "Select next occurrence",
        "editor::SelectAllMatches": "Select all occurrences",
        "editor::SplitSelectionIntoLines": "Split selection into lines",
        "editor::Tab": "Indent / Accept suggestion",
        "editor::Backtab": "Outdent",
        "editor::ToggleGitBlame": "Toggle git blame",
        "editor::Hover": "Show hover info",
        "editor::ExpandExcerpts": "Expand excerpts",
        "editor::OpenUrl": "Open URL under cursor",
        "editor::RevealInFileManager": "Reveal in Finder",
        "workspace::ToggleLeftDock": "Toggle left sidebar",
        "workspace::ToggleRightDock": "Toggle right sidebar",
        "workspace::ToggleBottomDock": "Toggle bottom panel",
        "workspace::NewTerminal": "New terminal",
        "workspace::CloseActiveItem": "Close active tab",
        "workspace::CloseAllItems": "Close all tabs",
        "workspace::ActivatePreviousPane": "Focus previous pane",
        "workspace::ActivateNextPane": "Focus next pane",
        "workspace::Save": "Save file",
        "workspace::SaveAll": "Save all files",
        "pane::SplitRight": "Split pane right",
        "pane::SplitDown": "Split pane down",
        "pane::CloseActiveItem": "Close active tab",
        "file_finder::Toggle": "Open file finder",
        "command_palette::Toggle": "Open command palette",
        "go_to_line::Toggle": "Go to line",
        "project_search::ToggleFocus": "Toggle project search",
        "project_symbols::Toggle": "Open project symbols",
        "outline::Toggle": "Open outline",
        "diagnostics::Deploy": "Open diagnostics",
        "terminal_panel::ToggleFocus": "Toggle terminal",
        "theme_selector::Toggle": "Open theme selector",
        "zed::OpenSettings": "Open settings",
        "zed::OpenKeymap": "Open keymap",
        "buffer_search::Deploy": "Find in file",
        "buffer_search::SelectAllMatches": "Select all search matches",
        "assistant::InlineAssist": "Inline AI assist",
        "assistant::ToggleFocus": "Toggle AI assistant",
        "tab_switcher::Toggle": "Open tab switcher",
        "markdown::OpenPreview": "Open markdown preview",
    ]

    static func parseOverrides() -> Profile? {
        let path = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".config/zed/keymap.json")

        guard let data = try? Data(contentsOf: path) else { return nil }

        let jsonString = stripJSONCComments(String(data: data, encoding: .utf8) ?? "")
        guard let jsonData = jsonString.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: jsonData) as? [[String: Any]]
        else {
            return nil
        }

        return buildProfile(from: json)
    }

    private static func buildProfile(from entries: [[String: Any]]) -> Profile? {
        var bindings: [Keybinding] = []

        for entry in entries {
            guard let bindingsDict = entry["bindings"] as? [String: Any] else { continue }

            for (key, action) in bindingsDict {
                let actionStr: String
                if let s = action as? String {
                    actionStr = s
                } else if let arr = action as? [Any], let first = arr.first as? String {
                    actionStr = first
                } else {
                    continue
                }

                let description = actionDescriptions[actionStr] ?? humanize(actionStr)
                let keys = parseKeyCombo(key)
                bindings.append(Keybinding(
                    keys: keys,
                    description: description,
                    tags: [actionStr]
                ))
            }
        }

        guard !bindings.isEmpty else { return nil }

        let category = KeybindingCategory(
            id: "custom-overrides",
            name: "Custom Overrides",
            icon: "star.fill",
            bindings: bindings
        )

        return Profile(
            id: "zed-custom",
            name: "Zed Custom",
            icon: "person.fill",
            categories: [category],
            cheatsheet: nil
        )
    }

    private static func parseKeyCombo(_ key: String) -> [String] {
        // "cmd-shift-p" -> ["Cmd", "Shift", "P"]
        key.split(separator: " ").flatMap { part in
            part.split(separator: "-").map { segment in
                let s = String(segment)
                switch s.lowercased() {
                case "cmd": return "Cmd"
                case "ctrl": return "Ctrl"
                case "shift": return "Shift"
                case "alt", "opt": return "Alt"
                case "enter", "return": return "Enter"
                case "escape", "esc": return "Esc"
                case "backspace": return "Backspace"
                case "tab": return "Tab"
                case "space": return "Space"
                case "up": return "Up"
                case "down": return "Down"
                case "left": return "Left"
                case "right": return "Right"
                default: return s.uppercased().count == 1 ? s.uppercased() : s
                }
            }
        }
    }

    private static func humanize(_ action: String) -> String {
        let parts = action.split(separator: ":")
        let name = parts.last.map(String.init) ?? action
        var result = ""
        for (i, char) in name.enumerated() {
            if i > 0 && char.isUppercase {
                result += " "
            }
            result.append(char)
        }
        return result
    }

    private static func stripJSONCComments(_ input: String) -> String {
        var result = ""
        var i = input.startIndex
        var inString = false

        while i < input.endIndex {
            let char = input[i]

            // Handle strings
            if char == "\"" && !inString {
                inString = true
                result.append(char)
                i = input.index(after: i)
                continue
            }

            if inString {
                if char == "\\" && input.index(after: i) < input.endIndex {
                    result.append(char)
                    i = input.index(after: i)
                    result.append(input[i])
                    i = input.index(after: i)
                    continue
                }
                if char == "\"" {
                    inString = false
                }
                result.append(char)
                i = input.index(after: i)
                continue
            }

            // Handle comments
            if char == "/" && input.index(after: i) < input.endIndex {
                let next = input[input.index(after: i)]
                if next == "/" {
                    // Line comment
                    let searchStart = input.index(after: i)
                    if let newline = input[searchStart...].firstIndex(of: "\n") {
                        i = input.index(after: newline)
                    } else {
                        break
                    }
                    continue
                } else if next == "*" {
                    // Block comment
                    let searchStart = input.index(i, offsetBy: 2)
                    if let end = input.range(of: "*/", range: searchStart..<input.endIndex) {
                        i = end.upperBound
                    } else {
                        break
                    }
                    continue
                }
            }

            result.append(char)
            i = input.index(after: i)
        }

        return result
    }
}
