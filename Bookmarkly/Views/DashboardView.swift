import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Folder.sortOrder) private var folders: [Folder]
    @Query private var bookmarks: [Bookmark]
    
    @State private var searchText = ""
    @State private var showingAddBookmark = false
    @State private var showingAddFolder = false
    @State private var clipboardURL: String?
    
    var body: some View {
        NavigationStack {
            List {
                if !searchText.isEmpty {
                    Section("Search Results") {
                        ForEach(bookmarks.filter {
                            $0.title.localizedCaseInsensitiveContains(searchText) ||
                            $0.url.localizedCaseInsensitiveContains(searchText) ||
                            ($0.note?.localizedCaseInsensitiveContains(searchText) ?? false)
                        }) { bookmark in
                            BookmarkRow(bookmark: bookmark)
                        }
                    }
                } else {
                    if bookmarks.isEmpty && searchText.isEmpty {
                        Section {
                            VStack(spacing: 16) {
                                Image(systemName: "bookmark.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundStyle(.blue.gradient)
                                    .padding(.top, 20)
                                
                                Text("Welcome to Bookmarkly")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                
                                Text("Your digital library starts here. Save links from Safari, your clipboard, or add them manually.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 20)
                                
                                Button {
                                    showingAddBookmark = true
                                } label: {
                                    Text("Add My First Bookmark")
                                        .fontWeight(.bold)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.blue)
                                        .foregroundColor(.white)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                                .padding(.top, 10)
                                .padding(.bottom, 20)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    
                    if let url = clipboardURL {
                    Section {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.blue.opacity(0.1))
                                    .frame(width: 44, height: 44)
                                Image(systemName: "link")
                                    .foregroundColor(.blue)
                                    .font(.title3)
                            }
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Link Found")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                Text(url)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }
                            
                            Spacer()
                            
                            Button("Save") {
                                saveClipboardURL(url)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                            .fontWeight(.bold)
                            
                            Button {
                                withAnimation {
                                    clipboardURL = nil
                                }
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .padding(8)
                                    .background(Color(.systemFill))
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.vertical, 6)
                    } header: {
                        Text("From Clipboard")
                    }
                }
                    
                    // Smart Folders Section
                    Section {
                        NavigationLink(value: SmartFolder.all) {
                            SmartFolderRow(folder: .all, count: bookmarks.count)
                        }
                        NavigationLink(value: SmartFolder.favorites) {
                            SmartFolderRow(folder: .favorites, count: bookmarks.filter { $0.isFavorite }.count)
                        }
                        NavigationLink(value: SmartFolder.unread) {
                            SmartFolderRow(folder: .unread, count: bookmarks.filter { !$0.isRead }.count)
                        }
                        NavigationLink(value: SmartFolder.recent) {
                            SmartFolderRow(folder: .recent, count: bookmarks.filter {
                                if let date = $0.lastAccessedDate {
                                    return Calendar.current.isDateInToday(date) || Calendar.current.isDateInYesterday(date)
                                }
                                return false
                            }.count)
                        }
                    } header: {
                        Text("Smart Folders")
                    }
                    
                    // Folders Section
                    Section {
                        ForEach(folders) { folder in
                            NavigationLink(value: folder) {
                                HStack {
                                    Image(systemName: folder.icon)
                                        .foregroundColor(Color(hex: folder.colorHex))
                                    Text(folder.name)
                                    Spacer()
                                    Text("\(folder.bookmarks?.count ?? 0)")
                                        .foregroundColor(.secondary)
                                        .font(.callout)
                                }
                            }
                        }
                        .onDelete(perform: deleteFolders)
                        
                        Button {
                            showingAddFolder = true
                        } label: {
                            Label("New Folder", systemImage: "folder.badge.plus")
                                .foregroundColor(.accentColor)
                        }
                    } header: {
                        HStack {
                            Text("My Folders")
                            Spacer()
                            EditButton()
                                .font(.caption)
                        }
                    }
                    
                    // Tags Section
                    let allTags = Array(Set(bookmarks.flatMap { $0.tags })).sorted()
                    if !allTags.isEmpty {
                        Section {
                            FlowLayout(items: allTags) { tag in
                                NavigationLink(value: tag) {
                                    Text("#\(tag)")
                                        .font(.caption)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color.accentColor.opacity(0.1))
                                        .foregroundColor(.accentColor)
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        } header: {
                            Text("Tags")
                        }
                    }
                }
            }
            .navigationTitle("Bookmarks")
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search title, URL, or notes")
            .navigationDestination(for: SmartFolder.self) { smartFolder in
                BookmarkListView(title: smartFolder.title, filter: smartFolder.filter)
            }
            .navigationDestination(for: Folder.self) { folder in
                BookmarkListView(title: folder.name, folder: folder)
            }
            .navigationDestination(for: String.self) { tag in
                BookmarkListView(title: "#\(tag)", tag: tag)
            }
            .refreshable {
                // Metadata update could happen here in the future
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                checkClipboard()
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            }
            //        .searchable(text: $searchText, prompt: "Search bookmarks")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    ShareLink(item: URL(string: "https://apps.apple.com")!) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack {
                        //                    Button {
                        //                        showingAddFolder = true
                        //                    } label: {
                        //                        Image(systemName: "folder.badge.plus")
                        //                    }
                        //                    Spacer()
                        //                    Text("\(bookmarks.count) Bookmarks")
                        //                        .font(.caption)
                        //                        .foregroundColor(.secondary)
                        ////                    Spacer()
                        Button {
                            showingAddBookmark = true
                        } label: {
                            Image(systemName: "square.and.pencil")
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddBookmark) {
            AddBookmarkView()
        }
        .sheet(isPresented: $showingAddFolder) {
            AddFolderView()
        }
        .onAppear {
            checkClipboard()
            ReminderService.shared.requestAuthorization()
        }
    }
    
    private func checkClipboard() {
        if let urlString = UIPasteboard.general.string, 
           let _ = URL(string: urlString),
           (urlString.hasPrefix("http://") || urlString.hasPrefix("https://")) {
            if !bookmarks.contains(where: { $0.url == urlString }) {
                withAnimation {
                    self.clipboardURL = urlString
                }
            }
        }
    }
    
    private func saveClipboardURL(_ urlString: String) {
        Task {
            let metadata = await MetadataService.shared.fetchMetadata(for: urlString)
            let bookmark = Bookmark(
                title: metadata?.title ?? urlString,
                url: urlString,
                note: metadata?.description,
                thumbnailURL: metadata?.thumbnailURL
            )
            modelContext.insert(bookmark)
            try? modelContext.save()
            withAnimation {
                self.clipboardURL = nil
            }
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
    }
    
    private func deleteFolders(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(folders[index])
        }
    }
}

enum SmartFolder: Hashable {
    case all, favorites, unread, recent
    
    var title: String {
        switch self {
        case .all: return "All Bookmarks"
        case .favorites: return "Favorites"
        case .unread: return "Unread"
        case .recent: return "Recent"
        }
    }
    
    var icon: String {
        switch self {
        case .all: return "tray.full.fill"
        case .favorites: return "star.fill"
        case .unread: return "envelope.badge.fill"
        case .recent: return "clock.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .all: return .blue
        case .favorites: return .yellow
        case .unread: return .orange
        case .recent: return .green
        }
    }
    
    var filter: (Bookmark) -> Bool {
        switch self {
        case .all: return { _ in true }
        case .favorites: return { $0.isFavorite }
        case .unread: return { !$0.isRead }
        case .recent: return { 
            if let date = $0.lastAccessedDate {
                return Calendar.current.isDateInToday(date) || Calendar.current.isDateInYesterday(date)
            }
            return false
        }
        }
    }
}

struct SmartFolderRow: View {
    let folder: SmartFolder
    let count: Int
    
    var body: some View {
        HStack {
            Image(systemName: folder.icon)
                .foregroundColor(folder.color)
                .frame(width: 24)
            Text(folder.title)
            Spacer()
            Text("\(count)")
                .foregroundColor(.secondary)
                .font(.callout)
        }
    }
}

struct FlowLayout<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    let items: Data
    let content: (Data.Element) -> Content
    
    var body: some View {
        var width = CGFloat.zero
        var height = CGFloat.zero
        
        return ZStack(alignment: .topLeading) {
            ForEach(items, id: \.self) { item in
                content(item)
                    .padding([.horizontal, .vertical], 4)
                    .alignmentGuide(.leading, computeValue: { d in
                        if (abs(width - d.width) > 300) {
                            width = 0
                            height -= d.height
                        }
                        let result = width
                        if item == items.last {
                            width = 0
                        } else {
                            width -= d.width
                        }
                        return result
                    })
                    .alignmentGuide(.top, computeValue: { d in
                        let result = height
                        if item == items.last {
                            height = 0
                        }
                        return result
                    })
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardView()
    }
}
