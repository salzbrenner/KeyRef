import SwiftUI

struct BindingListView: View {
    @Bindable var store: KeybindingsStore

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: .sectionHeaders) {
                ForEach(store.filteredCategories) { filtered in
                    Section {
                        ForEach(filtered.bindings, id: \.0.id) { binding, matchResult in
                            BindingRow(
                                binding: binding,
                                matchResult: matchResult,
                                searchText: store.searchText
                            )
                            .padding(.horizontal, 16)
                            .padding(.vertical, 4)
                        }
                    } header: {
                        sectionHeader(for: filtered.category)
                    }
                }

                if store.filteredCategories.isEmpty && !store.searchText.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 24))
                            .foregroundStyle(.tertiary)
                        Text("No matches for \"\(store.searchText)\"")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func sectionHeader(for category: KeybindingCategory) -> some View {
        HStack(spacing: 6) {
            Image(systemName: category.icon)
                .font(.system(size: 11))
            Text(category.name)
                .font(.system(size: 12, weight: .semibold))
                .textCase(.uppercase)
            Spacer()
        }
        .foregroundStyle(.secondary)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }
}
