import SwiftUI
import SwiftData

struct AddFolderView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var icon = "folder"
    @State private var colorHex = "#007AFF"
    
    let icons = ["folder", "star", "bookmark", "book", "briefcase", "lightbulb", "cart", "graduationcap", "hammer", "gamecontroller", "tv", "music.note", "camera", "photo", "paperplane", "airplane", "car", "bicycle", "figure.walk", "heart", "flag", "bell", "calendar", "person", "house", "creditcard", "keyboard", "display", "laptopcomputer", "iphone"]
    
    let colors = ["#007AFF", "#34C759", "#FF9500", "#AF52DE", "#FF2D55", "#5856D6", "#FF3B30", "#5AC8FA", "#4CD964", "#FFCC00", "#8E8E93", "#000000"]
    
    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Folder Name", text: $name)
                        .autocorrectionDisabled()
                }
                
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(icons, id: \.self) { symbol in
                                Button {
                                    icon = symbol
                                } label: {
                                    Image(systemName: symbol)
                                        .font(.title2)
                                        .frame(width: 44, height: 44)
                                        .background(icon == symbol ? Color(hex: colorHex) : Color(.secondarySystemFill))
                                        .foregroundColor(icon == symbol ? .white : .primary)
                                        .clipShape(Circle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                } header: {
                    Text("Icon")
                }
                
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(colors, id: \.self) { hex in
                                Button {
                                    colorHex = hex
                                } label: {
                                    Circle()
                                        .fill(Color(hex: hex))
                                        .frame(width: 44, height: 44)
                                        .overlay {
                                            if colorHex == hex {
                                                Image(systemName: "checkmark")
                                                    .foregroundColor(.white)
                                                    .fontWeight(.bold)
                                            }
                                        }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                } header: {
                    Text("Color")
                }
            }
            .navigationTitle("New Folder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveFolder()
                    }
                    .disabled(!isValid)
                    .fontWeight(.bold)
                }
            }
        }
    }
    
    private func saveFolder() {
        let folder = Folder(name: name, icon: icon, colorHex: colorHex)
        modelContext.insert(folder)
        try? modelContext.save()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        dismiss()
    }
}
