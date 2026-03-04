import SwiftUI

struct CategorySidebar: View {
    @Bindable var store: KeybindingsStore

    var body: some View {
        ScrollView {
            VStack(spacing: 2) {
                SidebarRow(
                    icon: "square.grid.2x2",
                    name: "All",
                    count: store.totalBindingCount,
                    isSelected: store.selectedCategoryId == nil
                )
                .onTapGesture {
                    store.selectedCategoryId = nil
                }

                Divider()
                    .padding(.vertical, 4)

                ForEach(store.categoriesWithCounts, id: \.0.id) { category, count in
                    SidebarRow(
                        icon: category.icon,
                        name: category.name,
                        count: count,
                        isSelected: store.selectedCategoryId == category.id
                    )
                    .onTapGesture {
                        store.selectedCategoryId = category.id
                    }
                }
            }
            .padding(8)
        }
    }
}

private struct SidebarRow: View {
    let icon: String
    let name: String
    let count: Int
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .frame(width: 20)
                .foregroundStyle(isSelected ? .white : .secondary)

            Text(name)
                .font(.system(size: 13))
                .foregroundStyle(isSelected ? .white : .primary)
                .lineLimit(1)

            Spacer()

            Text("\(count)")
                .font(.system(size: 11))
                .foregroundStyle(isSelected ? .white.opacity(0.8) : .secondary)
                .monospacedDigit()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            isSelected
                ? AnyShapeStyle(Color.accentColor)
                : AnyShapeStyle(.clear),
            in: RoundedRectangle(cornerRadius: 6)
        )
        .contentShape(Rectangle())
    }
}
