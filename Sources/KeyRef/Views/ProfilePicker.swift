import SwiftUI

struct ProfilePicker: View {
    @Bindable var store: KeybindingsStore

    var body: some View {
        if store.profiles.count > 1 {
            Menu {
                ForEach(store.profiles) { profile in
                    Button {
                        store.activeProfileId = profile.id
                        store.selectedCategoryId = nil
                    } label: {
                        Label(profile.name, systemImage: profile.icon)
                    }
                }
            } label: {
                profileLabel
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
        } else if let profile = store.activeProfile {
            HStack(spacing: 6) {
                Image(systemName: profile.icon)
                    .font(.system(size: 12))
                Text(profile.name)
                    .font(.system(size: 13, weight: .medium))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
        }
    }

    @ViewBuilder
    private var profileLabel: some View {
        HStack(spacing: 6) {
            if let profile = store.activeProfile {
                Image(systemName: profile.icon)
                    .font(.system(size: 12))
                Text(profile.name)
                    .font(.system(size: 13, weight: .medium))
            }
            Image(systemName: "chevron.up.chevron.down")
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8))
    }
}
