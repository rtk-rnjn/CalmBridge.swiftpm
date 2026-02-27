import SwiftUI

// MARK: - Phase 2: Grounding with Camera
struct GroundingPhase: View {
    @Binding var phase: Int
    @Binding var currentLevel: Int
    @State private var capturedImages: [UIImage] = []
    @State private var foundCount: Int = 0
    @State private var showingPicker = false
    
    let levels = [
        ("See", 5, "eye.fill", Color(red: 0.2, green: 0.35, blue: 0.5)),
        ("Feel", 4, "hand.wave.fill", Color(red: 0.35, green: 0.45, blue: 0.3)),
        ("Hear", 3, "waveform.path", Color(red: 0.45, green: 0.2, blue: 0.4)),
        ("Smell", 2, "nose.fill", Color(red: 0.5, green: 0.4, blue: 0.2)),
        ("Taste", 1, "mouth.fill", Color(red: 0.6, green: 0.2, blue: 0.2))
    ]
    
    var body: some View {
        VStack(spacing: 20) {
            let level = levels[currentLevel]
            
            VStack(spacing: 12) {
                Text("Focus Outward: \(level.0)")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundColor(AppTheme.deepNavy)
                
                Text(levelDescription)
                    .font(.system(.body, design: .rounded))
                    .foregroundColor(AppTheme.softText.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            if currentLevel == 0 {
                CameraDiscoveryView(images: $capturedImages, target: 5, onCapture: { showingPicker = true })
            } else {
                SimpleCheckGridView(count: level.1, found: $foundCount, color: level.3, icon: level.2)
            }
            
            Spacer()
            
            VStack(spacing: 12) {
                if currentLevel == 0 {
                    Button {
                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            showingPicker = true
                        }
                    } label: {
                        HStack {
                            Image(systemName: UIImagePickerController.isSourceTypeAvailable(.camera) ? "camera.fill" : "camera.badge.ellipsis")
                            Text(UIImagePickerController.isSourceTypeAvailable(.camera) ? "Capture Safe Object" : "Camera Unavailable")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.vertical, 18)
                        .frame(maxWidth: .infinity)
                        .background(UIImagePickerController.isSourceTypeAvailable(.camera) ? AppTheme.deepNavy : Color.gray)
                        .cornerRadius(22)
                    }
                    .disabled(capturedImages.count >= 5 || !UIImagePickerController.isSourceTypeAvailable(.camera))
                }
                
                Button {
                    nextLevel()
                } label: {
                    Text(currentLevel < 4 ? "Next Exercise" : "Final Grounding")
                        .font(.system(.headline, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.vertical, 18)
                        .frame(maxWidth: .infinity)
                        .background(isLevelComplete ? level.3 : level.3.opacity(0.4))
                        .cornerRadius(22)
                        .shadow(color: level.3.opacity(isLevelComplete ? 0.35 : 0), radius: 10, y: 5)
                }
                .disabled(!isLevelComplete)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .fullScreenCover(isPresented: $showingPicker) {
            ImagePicker(images: $capturedImages)
                .ignoresSafeArea()
        }
        .animation(.spring(), value: currentLevel)
    }
    
    var levelDescription: String {
        switch currentLevel {
        case 0: return "Slowly look around. Capture 5 safe, stationary objects."
        case 1: return "Focus on textures. Touch 4 things—soft, rough, cold, or warm."
        case 2: return "Close your eyes or look down. Identify 3 distinct noises."
        case 3: return "Take a deep breath. Can you smell 2 different scents?"
        case 4: return "Notice the environment. Identify 1 thing you can taste."
        default: return "Connect with your environment deeply."
        }
    }
    
    var isLevelComplete: Bool {
        if currentLevel == 0 { return capturedImages.count >= 5 }
        return foundCount >= levels[currentLevel].1
    }
    
    func nextLevel() {
        if currentLevel < 4 {
            withAnimation {
                currentLevel += 1
                foundCount = 0
            }
        } else {
            phase = 3
        }
    }
}

struct CameraDiscoveryView: View {
    @Binding var images: [UIImage]
    let target: Int
    var onCapture: () -> Void
    
    let columns = [
        GridItem(.flexible(), spacing: 15),
        GridItem(.flexible(), spacing: 15),
        GridItem(.flexible(), spacing: 15)
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 15) {
            ForEach(0..<target, id: \.self) { i in
                Button {
                    if i == images.count && UIImagePickerController.isSourceTypeAvailable(.camera) {
                        onCapture()
                    }
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                            .shadow(color: .black.opacity(0.05), radius: 5)
                        
                        if i < images.count {
                            Image(uiImage: images[i])
                                .resizable()
                                .scaledToFill()
                                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                                .aspectRatio(0.8, contentMode: .fill)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                        } else {
                            VStack(spacing: 8) {
                                Image(systemName: i == images.count ? "camera.fill" : "camera.viewfinder")
                                    .font(.system(size: 24))
                                Text("\(i + 1)")
                                    .font(.caption2.bold())
                            }
                            .foregroundColor(i == images.count ? AppTheme.dustyBlue : Color.gray.opacity(0.2))
                        }
                    }
                    .aspectRatio(0.8, contentMode: .fit)
                }
                .disabled(i != images.count)
            }
        }
        .padding(.horizontal, 30)
    }
}

struct SimpleCheckGridView: View {
    let count: Int
    @Binding var found: Int
    let color: Color
    let icon: String
    
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 15), count: 2), spacing: 15) {
            ForEach(0..<count, id: \.self) { i in
                Button {
                    if i == found {
                        withAnimation(.spring()) { found += 1 }
                    }
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(i < found ? color : Color.white)
                            .frame(height: 100)
                            .shadow(color: color.opacity(0.1), radius: 10)
                        
                        VStack(spacing: 8) {
                            Text("\(i + 1)")
                                .font(.system(.caption, design: .rounded).bold())
                                .foregroundColor(i < found ? .white.opacity(0.7) : color.opacity(0.3))
                            Image(systemName: i < found ? "checkmark.circle.fill" : icon)
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(i < found ? .white : color.opacity(0.5))
                        }
                    }
                }
                .scaleEffect(i < found ? 0.95 : 1.0)
                .disabled(i != found)
            }
        }
        .padding(.horizontal, 40)
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var images: [UIImage]
    
    func makeUIViewController(context: Context) -> UIViewController {
        if !UIImagePickerController.isSourceTypeAvailable(.camera) {
            let alert = UIAlertController(title: "Camera Unavailable", message: "This device does not have a camera available for this exercise.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            return alert
        }
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.allowsEditing = false
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let img = info[.originalImage] as? UIImage { parent.images.append(img) }
            picker.dismiss(animated: true)
        }
    }
}
