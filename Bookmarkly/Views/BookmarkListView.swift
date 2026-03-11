import SwiftUI
import SwiftData

struct BookmarkListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Bookmark.dateCreated, order: .reverse) private var bookmarks: [Bookmark]
    
    let title: String
    var filter: ((Bookmark) -> Bool)? = nil
    var folder: Folder? = nil
    var tag: String? = nil
    
    @State private var searchText = ""
    @State private var multiSelection = Set<UUID>()
    @State private var isEditing = false
    
    var filteredBookmarks: [Bookmark] {
        bookmarks.filter { bookmark in
            let matchesFilter: Bool
            if let folder = folder {
                matchesFilter = bookmark.folder?.id == folder.id
            } else if let tag = tag {
                matchesFilter = bookmark.tags.contains(tag)
            } else if let filter = filter {
                matchesFilter = filter(bookmark)
            } else {
                matchesFilter = true
            }
            
            if searchText.isEmpty {
                return matchesFilter
            }
            
            let matchesSearch = bookmark.title.localizedCaseInsensitiveContains(searchText) ||
                bookmark.url.localizedCaseInsensitiveContains(searchText) ||
                (bookmark.note?.localizedCaseInsensitiveContains(searchText) ?? false)
            
            return matchesFilter && matchesSearch
        }
    }
    
    var body: some View {
        List(selection: $multiSelection) {
            if filteredBookmarks.isEmpty {
                ContentUnavailableView(
                    searchText.isEmpty ? "No Bookmarks" : "No Results",
                    systemImage: searchText.isEmpty ? "bookmark" : "magnifyingglass",
                    description: Text(searchText.isEmpty ? "This collection is empty." : "Try a different search term.")
                )
            } else {
                ForEach(filteredBookmarks) { bookmark in
                    BookmarkRow(bookmark: bookmark)
                        .tag(bookmark.id)
                        .swipeActions(edge: .leading) {
                            Button {
                                bookmark.isFavorite.toggle()
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            } label: {
                                Label(bookmark.isFavorite ? "Unfavorite" : "Favorite", 
                                      systemImage: bookmark.isFavorite ? "star.slash.fill" : "star.fill")
                            }
                            .tint(.yellow)
                        }
                }
            }
        }
        .navigationTitle(title)
        .toolbar(.hidden, for: .tabBar)
        .searchable(text: $searchText, prompt: "Search in \(title)")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
            
            if !multiSelection.isEmpty {
                ToolbarItem(placement: .bottomBar) {
                    HStack {
                        Button(role: .destructive) {
                            deleteSelected()
                        } label: {
                            Label("Delete Selected", systemImage: "trash")
                        }
                        Spacer()
                        Button {
                            markSelectedAsRead()
                        } label: {
                            Label("Mark as Read", systemImage: "checkmark.circle")
                        }
                    }
                }
            }
        }
        .onAppear {
            // Update last accessed
            for b in filteredBookmarks {
                b.lastAccessedDate = Date()
            }
        }
    }
    
    private func deleteSelected() {
        for id in multiSelection {
            if let b = bookmarks.first(where: { $0.id == id }) {
                modelContext.delete(b)
            }
        }
        multiSelection.removeAll()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
    
    private func markSelectedAsRead() {
        for id in multiSelection {
            if let b = bookmarks.first(where: { $0.id == id }) {
                b.isRead = true
            }
        }
        multiSelection.removeAll()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
