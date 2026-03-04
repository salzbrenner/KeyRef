import Foundation

struct CheatsheetGroup: Codable, Identifiable {
    let id: String
    let name: String
    let icon: String
    let bindings: [Keybinding]
}

struct Profile: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let categories: [KeybindingCategory]
    let cheatsheet: [CheatsheetGroup]?

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: Profile, rhs: Profile) -> Bool { lhs.id == rhs.id }
}

struct KeybindingCategory: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let bindings: [Keybinding]

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: KeybindingCategory, rhs: KeybindingCategory) -> Bool { lhs.id == rhs.id }
}

struct Keybinding: Codable, Identifiable, Hashable {
    let keys: [String]
    let description: String
    let tags: [String]?

    var id: String { keys.joined(separator: "|") + ":" + description }

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: Keybinding, rhs: Keybinding) -> Bool { lhs.id == rhs.id }
}
