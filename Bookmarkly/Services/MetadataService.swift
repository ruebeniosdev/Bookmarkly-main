import Foundation
import SwiftData

@MainActor
class MetadataService {
    static let shared = MetadataService()
    
    private init() {}
    
    struct PageMetadata {
        let title: String?
        let description: String?
        let thumbnailURL: String?
    }
    
    func fetchMetadata(for urlString: String) async -> PageMetadata? {
        var finalURLString = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if !finalURLString.lowercased().hasPrefix("http://") && !finalURLString.lowercased().hasPrefix("https://") {
            finalURLString = "https://" + finalURLString
        }
        
        guard let url = URL(string: finalURLString) else { return nil }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let html = String(data: data, encoding: .utf8) else { return nil }
            
            let title = extractMetaContent(from: html, property: "og:title") ?? extractTagContent(from: html, tag: "title")
            let description = extractMetaContent(from: html, property: "og:description") ?? extractMetaContent(from: html, name: "description")
            let thumbnailURL = extractMetaContent(from: html, property: "og:image")
            
            return PageMetadata(title: title, description: description, thumbnailURL: thumbnailURL)
        } catch {
            print("Error fetching metadata: \(error)")
            return nil
        }
    }
    
    private func extractMetaContent(from html: String, property: String? = nil, name: String? = nil) -> String? {
        let pattern: String
        if let property = property {
            pattern = "<meta.*?property=\"\(property)\".*?content=\"(.*?)\""
        } else if let name = name {
            pattern = "<meta.*?name=\"\(name)\".*?content=\"(.*?)\""
        } else {
            return nil
        }
        
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else { return nil }
        let range = NSRange(html.startIndex..<html.endIndex, in: html)
        
        if let match = regex.firstMatch(in: html, options: [], range: range) {
            if let contentRange = Range(match.range(at: 1), in: html) {
                return String(html[contentRange])
                    .replacingOccurrences(of: "&amp;", with: "&")
                    .replacingOccurrences(of: "&quot;", with: "\"")
            }
        }
        return nil
    }
    
    private func extractTagContent(from html: String, tag: String) -> String? {
        let pattern = "<\(tag)>(.*?)</\(tag)>"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) else { return nil }
        let range = NSRange(html.startIndex..<html.endIndex, in: html)
        
        if let match = regex.firstMatch(in: html, options: [], range: range) {
            if let contentRange = Range(match.range(at: 1), in: html) {
                return String(html[contentRange])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .replacingOccurrences(of: "&amp;", with: "&")
                    .replacingOccurrences(of: "&quot;", with: "\"")
            }
        }
        return nil
    }
}
