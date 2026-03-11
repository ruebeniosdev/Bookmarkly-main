import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var bookmarks: [Bookmark]
    @Query private var folders: [Folder]
    
    @State private var showingResetAlert = false
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Image(systemName: "bookmark.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.blue)
                            .font(.system(size: 60))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Bookmarkly")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("Save Bookmarks")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.leading, 12)
                    }
                    .padding(.vertical, 16)
                    .listRowBackground(Color.clear)
                }
                
                Section {
                    HStack {
                        Label("Total Bookmarks", systemImage: "bookmark")
                        Spacer()
                        Text("\(bookmarks.count)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Label("Favorites", systemImage: "star")
                        Spacer()
                        Text("\(bookmarks.filter { $0.isFavorite }.count)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Label("Unread", systemImage: "envelope.badge")
                        Spacer()
                        Text("\(bookmarks.filter { !$0.isRead }.count)")
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("Statistics")
                }
                
                Section {
                    Button {
                        exportBookmarks()
                    } label: {
                        Label("Export Bookmarks", systemImage: "square.and.arrow.up")
                    }
                    
                    Button {
                        importBookmarks()
                    } label: {
                        Label("Import Bookmarks", systemImage: "square.and.arrow.down")
                    }
                } header: {
                    Text("Data Management")
                }
                
                Section {
//                    Link(destination: URL(string: "https://apps.apple.com")!) {
//                        Label("Rate App", systemImage: "star.bubble")
//                    }
//                    
//                    ShareLink(item: URL(string: "https://apps.apple.com")!) {
//                        Label("Share App", systemImage: "square.and.arrow.up")
//                    }
                    
                    Link(destination: URL(string: "mailto:akankobatengr@gmail.com")!) {
                        Label("Contact Support", systemImage: "envelope")
                    }
                } header: {
                    Text("About")
                }
                
                Section {
                    Button(role: .destructive) {
                        showingResetAlert = true
                    } label: {
                        Label("Reset All Data", systemImage: "trash")
                    }
                }
                
                Section {
                    Text("Version 1.0.0")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Settings")
            .alert("Reset All Data?", isPresented: $showingResetAlert) {
                Button("Reset All", role: .destructive) {
                    resetAllData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will delete all your bookmarks and folders. This action cannot be undone.")
            }
        }
    }
    
    private func resetAllData() {
        for bookmark in bookmarks {
            modelContext.delete(bookmark)
        }
        for folder in folders {
            modelContext.delete(folder)
        }
        try? modelContext.save()
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    }
    
    private func exportBookmarks() {
        // Simple export as text or JSON
        let content = bookmarks.map { "\($0.title): \($0.url)" }.joined(separator: "\n")
        let av = UIActivityViewController(activityItems: [content], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = scene.windows.first?.rootViewController {
            rootVC.present(av, animated: true)
        }
    }
    
    private func importBookmarks() {
        // Implement import later if needed
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: [Bookmark.self, Folder.self], inMemory: true)
}
