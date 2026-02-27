import SwiftUI

// MARK: - Models
struct AnchorItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var note: String
    var date: Date = Date()
    var imageData: Data?
}

// MARK: - App State
enum AppState {
    case home
    case selfPanic
    case helpingOther
    case vault
}
