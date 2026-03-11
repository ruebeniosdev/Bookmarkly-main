import SwiftUI
import SwiftData

struct AddBookmarkView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Folder.name) private var folders: [Folder]
    
    @State private var urlString = ""
    @State private var title = ""
    @State private var note = ""
    @State private var tagsString = ""
    @State private var selectedFolder: Folder?
    @State private var isFavorite = false
    @State private var isFetching = false
    @State private var hasFetched = false
    @State private var thumbnailURL: String?
    
    var isValid: Bool {
        !urlString.isEmpty && (URL(string: urlString) != nil || URL(string: "https://" + urlString) != nil)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        TextField("URL", text: $urlString)
                            .keyboardType(.URL)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .submitLabel(.done)
                            .onChange(of: urlString) { _, newValue in
                                if newValue.count > 10 && !hasFetched {
                                    fetchMetadata(from: newValue)
                                }
                            }
                        
                        if isFetching {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else if hasFetched {
                            Button {
                                fetchMetadata(from: urlString)
                            } label: {
                                Image(systemName: "arrow.clockwise")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    
                    TextField("Title", text: $title)
                        .submitLabel(.next)
                    
                    TextField("Note (Optional)", text: $note, axis: .vertical)
                        .lineLimit(3...5)
                } header: {
                    Text("Bookmark Details")
                }
                
                if hasFetched {
                    Section {
                        HStack(spacing: 12) {
                            if let thumbnailStr = thumbnailURL, let url = URL(string: thumbnailStr) {
                                AsyncImage(url: url) { image in
                                    image.resizable()
                                         .aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    Color.gray.opacity(0.1)
                                }
                                .frame(width: 60, height: 60)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(title)
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .lineLimit(1)
                                if !note.isEmpty {
                                    Text(note)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(2)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    } header: {
                        Text("Preview")
                    }
                }
                
                Section {
                    TextField("Tags (comma separated)", text: $tagsString)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("Tags")
                }
                
                Section {
                    Picker("Folder", selection: $selectedFolder) {
                        Text("None").tag(nil as Folder?)
                        ForEach(folders) { folder in
                            Text(folder.name).tag(folder as Folder?)
                        }
                    }
                    
                    Toggle("Mark as Favorite", isOn: $isFavorite)
                } header: {
                    Text("Organization")
                }
            }
            .navigationTitle("New Bookmark")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveBookmark()
                    }
                    .disabled(!isValid)
                    .fontWeight(.bold)
                }
            }
        }
    }
    
    private func fetchMetadata(from urlString: String) {
        isFetching = true
        
        Task {
            if let metadata = await MetadataService.shared.fetchMetadata(for: urlString) {
                await MainActor.run {
                    if self.title.isEmpty, let fetchedTitle = metadata.title {
                        self.title = fetchedTitle
                    }
                    if self.note.isEmpty, let fetchedDesc = metadata.description {
                        self.note = fetchedDesc
                    }
                    self.thumbnailURL = metadata.thumbnailURL
                    self.isFetching = false
                    self.hasFetched = true
                }
            } else {
                await MainActor.run {
                    self.isFetching = false
                }
            }
        }
    }
    
    private func saveBookmark() {
        var finalURLString = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if !finalURLString.lowercased().hasPrefix("http://") && !finalURLString.lowercased().hasPrefix("https://") {
            finalURLString = "https://" + finalURLString
        }
        
        let tags = tagsString.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        
        let bookmark = Bookmark(
            title: title.isEmpty ? finalURLString : title,
            url: finalURLString,
            note: note.isEmpty ? nil : note,
            isFavorite: isFavorite,
            folder: selectedFolder,
            tags: tags,
            thumbnailURL: thumbnailURL
        )
        
        modelContext.insert(bookmark)
        try? modelContext.save()
        dismiss()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}

#Preview {
    AddBookmarkView()
        .modelContainer(for: [Bookmark.self, Folder.self], inMemory: true)
}
