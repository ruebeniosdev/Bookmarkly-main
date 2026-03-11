import SwiftUI
import SwiftData

struct BookmarkRow: View {
    let bookmark: Bookmark
    @Environment(\.openURL) private var openURL
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationLink(destination: BookmarkDetailView(bookmark: bookmark)) {
            HStack(spacing: 12) {
                if let thumbnailStr = bookmark.thumbnailURL, let thumbnailURL = URL(string: thumbnailStr) {
                    AsyncImage(url: thumbnailURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 80, height: 80)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        default:
                            FaviconView(url: bookmark.faviconURL)
                        }
                    }
                } else {
                    FaviconView(url: bookmark.faviconURL)
                        .frame(width: 44, height: 44)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(bookmark.title)
                            .font(.headline)
                            .lineLimit(2)
                            .foregroundColor(.primary)
                        
                        if bookmark.isFavorite {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.caption)
                        }
                        
                        if !bookmark.isRead {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 8, height: 8)
                        }
                    }
                    
                    Text(bookmark.domain)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    if let note = bookmark.note, !note.isEmpty {
                        Text(note)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    if !bookmark.tags.isEmpty {
                        HStack(spacing: 4) {
                            ForEach(bookmark.tags.prefix(3), id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.system(size: 10, weight: .medium))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.accentColor.opacity(0.1))
                                    .foregroundColor(.accentColor)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.top, 2)
                    }
                }
                
                Spacer()
                
                if let folder = bookmark.folder {
                    Image(systemName: folder.icon)
                        .foregroundColor(Color(hex: folder.colorHex))
                        .font(.caption)
                }
            }
            .padding(.vertical, 8)
            .contentShape(Rectangle())
            .contextMenu {
                Button {
                    if let url = URL(string: bookmark.url) {
                        openURL(url)
                        bookmark.lastAccessedDate = Date()
                        bookmark.isRead = true
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }
                } label: {
                    Label("Open in Safari", systemImage: "safari")
                }
                
                Button {
                    bookmark.isFavorite.toggle()
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Label(bookmark.isFavorite ? "Unfavorite" : "Favorite", systemImage: bookmark.isFavorite ? "star.slash.fill" : "star.fill")
                }
                
                Button {
                    bookmark.isRead.toggle()
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Label(bookmark.isRead ? "Mark as Unread" : "Mark as Read", systemImage: bookmark.isRead ? "envelope.badge" : "checkmark.circle")
                }
                
                ShareLink(item: URL(string: bookmark.url)!) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
                
                Divider()
                
                Button(role: .destructive) {
                    modelContext.delete(bookmark)
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
            .swipeActions(edge: .trailing) {
                Button(role: .destructive) {
                    modelContext.delete(bookmark)
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    Label("Delete", systemImage: "trash")
                }
                
                Button {
                    if let url = URL(string: bookmark.url) {
                        openURL(url)
                        bookmark.lastAccessedDate = Date()
                        bookmark.isRead = true
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }
                } label: {
                    Label("Open in Safari", systemImage: "safari")
                }
                .tint(.blue)
            }
        }
        .buttonStyle(.plain)
    }
}

struct FaviconView: View {
    let url: URL?
    
    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                placeholder
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            case .failure(_):
                placeholder
            @unknown default:
                placeholder
            }
        }
    }
    
    var placeholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.tertiarySystemFill))
                .frame(width: 40, height: 40)
            
            Image(systemName: "globe")
                .foregroundColor(.secondary)
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
