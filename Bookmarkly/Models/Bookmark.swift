import Foundation
import SwiftData

@Model
final class Bookmark {
    var id: UUID
    var title: String
    var url: String
    var note: String?
    var isFavorite: Bool
    var isRead: Bool
    var dateCreated: Date
    var lastAccessedDate: Date?
    var thumbnailURL: String?
    var tags: [String]
    var reminderDate: Date?
    var folder: Folder?
    
    init(title: String, url: String, note: String? = nil, isFavorite: Bool = false, folder: Folder? = nil, tags: [String] = [], thumbnailURL: String? = nil, reminderDate: Date? = nil) {
        self.id = UUID()
        self.title = title
        self.url = url
        self.note = note
        self.isFavorite = isFavorite
        self.isRead = false
        self.dateCreated = Date()
        self.lastAccessedDate = Date()
        self.tags = tags
        self.thumbnailURL = thumbnailURL
        self.reminderDate = reminderDate
        self.folder = folder
    }
    
    var domain: String {
        guard let url = URL(string: url), let host = url.host() else { return "" }
        return host.replacingOccurrences(of: "www.", with: "")
    }
    
    var faviconURL: URL? {
        URL(string: "https://www.google.com/s2/favicons?domain=\(domain)&sz=64")
    }
}
