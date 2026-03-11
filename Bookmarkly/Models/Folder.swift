import Foundation
import SwiftData

@Model
final class Folder {
    var id: UUID
    var name: String
    var icon: String // SF Symbol name
    var colorHex: String
    var sortOrder: Int
    var isPinned: Bool
    
    @Relationship(deleteRule: .cascade, inverse: \Bookmark.folder)
    var bookmarks: [Bookmark]?
    
    init(name: String, icon: String = "folder", colorHex: String = "#007AFF", sortOrder: Int = 0, isPinned: Bool = false) {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
        self.sortOrder = sortOrder
        self.isPinned = isPinned
        self.bookmarks = []
    }
}
