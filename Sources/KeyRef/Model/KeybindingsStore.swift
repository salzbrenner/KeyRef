import Foundation
import Observation

@Observable
final class KeybindingsStore {
    var profiles: [Profile] = []
    var activeProfileId: String?
    var searchText: String = ""
    var selectedCategoryId: String?

    private var userProfilesSource: DispatchSourceFileSystemObject?
    private var zedKeymapSource: DispatchSourceFileSystemObject?

    var activeProfile: Profile? {
        profiles.first { $0.id == activeProfileId }
    }

    var filteredCategories: [FilteredCategory] {
        guard let profile = activeProfile else { return [] }

        let categories: [KeybindingCategory]
        if let selectedCategoryId {
            categories = profile.categories.filter { $0.id == selectedCategoryId }
        } else {
            categories = profile.categories
        }

        if searchText.isEmpty {
            return categories.map { cat in
                FilteredCategory(category: cat, bindings: cat.bindings.map { ($0, nil) })
            }
        }

        let query = searchText
        var result: [FilteredCategory] = []

        for cat in categories {
            var matchedBindings: [(Keybinding, FuzzyMatchResult?)] = []
            for binding in cat.bindings {
                if let matchResult = FuzzyMatch.matchBinding(binding, query: query) {
                    matchedBindings.append((binding, matchResult))
                }
            }
            if !matchedBindings.isEmpty {
                matchedBindings.sort { ($0.1?.score ?? 0) > ($1.1?.score ?? 0) }
                result.append(FilteredCategory(category: cat, bindings: matchedBindings))
            }
        }

        return result
    }

    var categoriesWithCounts: [(KeybindingCategory, Int)] {
        guard let profile = activeProfile else { return [] }

        if searchText.isEmpty {
            return profile.categories.map { ($0, $0.bindings.count) }
        }

        let query = searchText
        return profile.categories.compactMap { cat in
            let count = cat.bindings.filter {
                FuzzyMatch.matchBinding($0, query: query) != nil
            }.count
            return count > 0 ? (cat, count) : nil
        }
    }

    var totalBindingCount: Int {
        guard let profile = activeProfile else { return 0 }

        if searchText.isEmpty {
            return profile.categories.reduce(0) { $0 + $1.bindings.count }
        }

        let query = searchText
        return profile.categories.reduce(0) { total, cat in
            total + cat.bindings.filter {
                FuzzyMatch.matchBinding($0, query: query) != nil
            }.count
        }
    }

    init() {
        loadProfiles()
        watchUserProfiles()
    }

    func resetSearch() {
        searchText = ""
        selectedCategoryId = nil
    }

    // MARK: - Profile Loading

    private func loadProfiles() {
        var loaded: [Profile] = []

        // Load bundled profiles
        if let urls = Bundle.module.urls(forResourcesWithExtension: "json", subdirectory: "profiles") {
            for url in urls {
                if let profile = loadProfile(from: url) {
                    loaded.append(profile)
                }
            }
        }

        // Load user profiles from ~/.config/keyref/profiles/
        let userDir = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".config/keyref/profiles")

        if let contents = try? FileManager.default.contentsOfDirectory(
            at: userDir,
            includingPropertiesForKeys: nil
        ) {
            for url in contents where url.pathExtension == "json" {
                if let profile = loadProfile(from: url) {
                    loaded.removeAll { $0.id == profile.id }
                    loaded.append(profile)
                }
            }
        }

        // Load Zed custom overrides
        if let zedProfile = ZedKeymapParser.parseOverrides() {
            loaded.append(zedProfile)
        }

        profiles = loaded
        if activeProfileId == nil || !loaded.contains(where: { $0.id == activeProfileId }) {
            activeProfileId = loaded.first?.id
        }
    }

    private func loadProfile(from url: URL) -> Profile? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Profile.self, from: data)
    }

    // MARK: - File Watching

    private func watchUserProfiles() {
        let userDir = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".config/keyref/profiles")

        try? FileManager.default.createDirectory(at: userDir, withIntermediateDirectories: true)

        if let fd = openFileDescriptor(at: userDir.path) {
            let source = DispatchSource.makeFileSystemObjectSource(
                fileDescriptor: fd,
                eventMask: [.write, .rename, .delete],
                queue: .main
            )
            source.setEventHandler { [weak self] in
                self?.loadProfiles()
            }
            source.setCancelHandler {
                close(fd)
            }
            source.resume()
            userProfilesSource = source
        }

        watchZedKeymap()
    }

    private func watchZedKeymap() {
        let zedKeymap = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".config/zed/keymap.json")

        guard FileManager.default.fileExists(atPath: zedKeymap.path) else { return }
        guard let fd = openFileDescriptor(at: zedKeymap.path) else { return }

        let source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fd,
            eventMask: [.write, .rename],
            queue: .main
        )
        source.setEventHandler { [weak self] in
            self?.loadProfiles()
        }
        source.setCancelHandler {
            close(fd)
        }
        source.resume()
        zedKeymapSource = source
    }

    private func openFileDescriptor(at path: String) -> Int32? {
        let fd = open(path, O_EVTONLY)
        return fd >= 0 ? fd : nil
    }
}

struct FilteredCategory: Identifiable {
    let category: KeybindingCategory
    let bindings: [(Keybinding, FuzzyMatchResult?)]
    var id: String { category.id }
}
