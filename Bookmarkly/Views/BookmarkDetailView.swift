import SwiftUI
import SwiftData

struct BookmarkDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Folder.name) private var folders: [Folder]
    
    @Bindable var bookmark: Bookmark
    
    @State private var showingDeleteAlert = false
    @State private var isEditingTags = false
    @State private var newTag = ""
    
    var body: some View {
        Form {
            Section {
                TextField("Title", text: $bookmark.title)
                    .font(.headline)
                
                TextField("URL", text: $bookmark.url)
                    .font(.subheadline)
                    .foregroundColor(.blue)
                    .keyboardType(.URL)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                
                TextField("Notes", text: Binding(
                    get: { bookmark.note ?? "" },
                    set: { bookmark.note = $0.isEmpty ? nil : $0 }
                ), axis: .vertical)
                .lineLimit(3...10)
            } header: {
                Text("Information")
            }
            
            Section {
                Picker("Folder", selection: $bookmark.folder) {
                    Text("None").tag(nil as Folder?)
                    ForEach(folders) { folder in
                        Text(folder.name).tag(folder as Folder?)
                    }
                }
                
                Toggle("Favorite", isOn: $bookmark.isFavorite)
                Toggle("Mark as Read", isOn: $bookmark.isRead)
            } header: {
                Text("Organization")
            }
            
            Section {
                Toggle("Set Reminder", isOn: Binding(
                    get: { bookmark.reminderDate != nil },
                    set: { if $0 { bookmark.reminderDate = Date().addingTimeInterval(3600) } else { bookmark.reminderDate = nil } }
                ))
                
                if let date = bookmark.reminderDate {
                    DatePicker("Reminder Time", selection: Binding(
                        get: { date },
                        set: { bookmark.reminderDate = $0 }
                    ), displayedComponents: [.date, .hourAndMinute])
                    .onChange(of: bookmark.reminderDate) { _, _ in
                        ReminderService.shared.scheduleReminder(for: bookmark)
                    }
                }
            } header: {
                Text("Reminders")
            }
            
            Section {
                FlowLayout(items: bookmark.tags) { tag in
                    HStack(spacing: 4) {
                        Text("#\(tag)")
                        Button {
                            bookmark.tags.removeAll { $0 == tag }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.caption2)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.accentColor.opacity(0.1))
                    .foregroundColor(.accentColor)
                    .clipShape(Capsule())
                }
                
                HStack {
                    TextField("Add tag...", text: $newTag)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .onSubmit {
                            addTag()
                        }
                    
                    Button(action: addTag) {
                        Image(systemName: "plus.circle.fill")
                    }
                    .disabled(newTag.isEmpty)
                }
            } header: {
                Text("Tags")
            }
            
            Section {
                Button(role: .destructive) {
                    showingDeleteAlert = true
                } label: {
                    HStack {
                        Spacer()
                        Text("Delete Bookmark")
                        Spacer()
                    }
                }
            }
        }
        .navigationTitle("Edit Bookmark")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .alert("Delete Bookmark?", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                deleteBookmark()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to permanently delete this bookmark?")
        }
        .onDisappear {
            if bookmark.reminderDate != nil {
                ReminderService.shared.scheduleReminder(for: bookmark)
            } else {
                ReminderService.shared.cancelReminder(for: bookmark)
            }
            try? modelContext.save()
        }
    }
    
    private func addTag() {
        let tag = newTag.trimmingCharacters(in: .whitespacesAndNewlines)
        if !tag.isEmpty && !bookmark.tags.contains(tag) {
            bookmark.tags.append(tag)
            newTag = ""
        }
    }
    
    private func deleteBookmark() {
        ReminderService.shared.cancelReminder(for: bookmark)
        modelContext.delete(bookmark)
        try? modelContext.save()
        dismiss()
    }
}
