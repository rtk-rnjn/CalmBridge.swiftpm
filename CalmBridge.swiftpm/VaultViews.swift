import SwiftUI

// MARK: - Vault View
struct VaultView: View {
    @Binding var currentState: AppState
    @Binding var items: [AnchorItem]
    @State private var showingAdd = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                
                if items.isEmpty {
                    VStack(spacing: 25) {
                        Image(systemName: "lock.shield")
                            .font(.system(size: 90))
                            .foregroundColor(AppTheme.deepNavy.opacity(0.1))
                        
                        Text("Secure Your Peace")
                            .font(.title3.bold())
                        
                        Text("Add photos and notes of things that make you feel safe. They will be here whenever you need a reminder.")
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                            .foregroundColor(.secondary)
                        
                        Button { showingAdd = true } label: {
                            Text("Add Your First Anchor")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 30)
                                .padding(.vertical, 15)
                                .background(AppTheme.mutedLavender)
                                .cornerRadius(20)
                        }
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 20) {
                            ForEach(items) { item in
                                NavigationLink(destination: VaultDetailView(item: item, onDelete: {
                                    if let index = items.firstIndex(where: { $0.id == item.id }) {
                                        items.remove(at: index)
                                        saveToDefaults()
                                    }
                                })) {
                                    VaultCard(item: item)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Vault")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { currentState = .home } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "house.fill")
                            Text("Home")
                                .fontWeight(.bold)
                        }
                        .foregroundColor(AppTheme.deepNavy)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingAdd = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(AppTheme.deepNavy)
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $showingAdd) {
            AddAnchorView(items: $items)
        }
    }
    
    func saveToDefaults() {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: "AnchorVault")
        }
    }
}

struct VaultDetailView: View {
    let item: AnchorItem
    var onDelete: () -> Void
    @Environment(\.dismiss) var dismiss
    @State private var showingDeleteAlert = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                if let data = item.imageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(24)
                        .shadow(radius: 10)
                }
                
                VStack(alignment: .leading, spacing: 15) {
                    Text(item.title)
                        .font(.system(.title, design: .rounded).bold())
                        .foregroundColor(AppTheme.deepNavy)
                    
                    Text(item.date, style: .date)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Divider()
                    
                    Text(item.note)
                        .font(.body)
                        .lineSpacing(6)
                        .foregroundColor(AppTheme.softText)
                }
                .padding(.horizontal, 5)
            }
            .padding(25)
        }
        .navigationBarTitleDisplayMode(.inline)
        .background(AppTheme.background.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(role: .destructive) {
                    showingDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
        }
        .alert("Delete Anchor?", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                onDelete()
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to remove this safety anchor? This cannot be undone.")
        }
    }
}

struct VaultCard: View {
    let item: AnchorItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let data = item.imageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .cornerRadius(20)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(item.title)
                    .font(.headline)
                    .foregroundColor(AppTheme.deepNavy)
                Text(item.note)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                
                HStack {
                    Image(systemName: "calendar")
                    Text(item.date, style: .date)
                }
                .font(.caption)
                .foregroundColor(.secondary.opacity(0.8))
                .padding(.top, 4)
            }
            .padding(.horizontal, 8)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(28)
        .contentShape(Rectangle()) // Ensures the whole card is clickable even in empty spaces
        .shadow(color: Color.black.opacity(0.04), radius: 10)
    }
}

struct AddAnchorView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var items: [AnchorItem]
    
    @State private var title = ""
    @State private var note = ""
    @State private var selectedImage: UIImage?
    @State private var showingImagePicker = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Anchor Details")) {
                    TextField("Title (e.g., My Favorite Beach)", text: $title)
                    TextEditor(text: $note)
                        .frame(height: 120)
                }
                
                Section(header: Text("Safety Imagery")) {
                    ZStack {
                        if let img = selectedImage {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 250)
                                .cornerRadius(20)
                        } else {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.gray.opacity(0.1))
                                .frame(height: 150)
                            VStack(spacing: 12) {
                                Image(systemName: "photo.on.rectangle.angled")
                                    .font(.system(size: 40))
                                Text("Tap to select photo")
                                    .font(.caption.bold())
                            }
                            .foregroundColor(.gray)
                        }
                    }
                    .onTapGesture { 
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        showingImagePicker = true 
                    }
                    
                    Button(selectedImage == nil ? "Pick from Library" : "Change Image") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        showingImagePicker = true
                    }
                }
            }
            .scrollDismissesKeyboard(.immediately)
            .navigationTitle("Add to Vault")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Dismiss") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let newItem = AnchorItem(title: title, note: note, imageData: selectedImage?.jpegData(compressionQuality: 0.6))
                        items.append(newItem)
                        saveToDefaults()
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .disabled(title.isEmpty)
                }
            }
            .fullScreenCover(isPresented: $showingImagePicker) {
                SingleImagePicker(image: $selectedImage)
                    .ignoresSafeArea()
            }
        }
    }
    
    func saveToDefaults() {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: "AnchorVault")
        }
    }
}

struct SingleImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: SingleImagePicker
        init(_ parent: SingleImagePicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let img = info[.originalImage] as? UIImage { parent.image = img }
            picker.dismiss(animated: true)
        }
    }
}
