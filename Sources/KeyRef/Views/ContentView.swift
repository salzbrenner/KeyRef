import SwiftUI

struct ContentView: View {
    @Bindable var store: KeybindingsStore

    var body: some View {
        VStack(spacing: 0) {
            // Top bar
            HStack(spacing: 12) {
                ProfilePicker(store: store)
                SearchBar(text: $store.searchText)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()

            // Main content
            HStack(spacing: 0) {
                CategorySidebar(store: store)
                    .frame(width: 200)

                Divider()

                BindingListView(store: store)
            }
        }
        .background(.ultraThinMaterial)
    }
}
