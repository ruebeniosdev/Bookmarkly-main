import SwiftUI
import SwiftData

struct FavoritesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Bookmark> { $0.isFavorite }, sort: \Bookmark.dateCreated, order: .reverse) private var favorites: [Bookmark]
    
    var body: some View {
        NavigationStack {
            List {
                if favorites.isEmpty {
                    ContentUnavailableView(
                        "No Favorites",
                        systemImage: "star",
                        description: Text("Swipe right on a bookmark to favorite it.")
                    )
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(favorites) { bookmark in
                        BookmarkRow(bookmark: bookmark)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    modelContext.delete(bookmark)
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .swipeActions(edge: .leading) {
                                Button {
                                    bookmark.isFavorite.toggle()
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                } label: {
                                    Label("Unfavorite", systemImage: "star.slash.fill")
                                }
                                .tint(.yellow)
                            }
                    }
                }
            }
            .navigationTitle("Favorites")
        }
    }
}

#Preview {
    FavoritesView()
        .modelContainer(for: [Bookmark.self, Folder.self], inMemory: true)
}
