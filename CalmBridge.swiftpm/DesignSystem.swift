import SwiftUI

// MARK: - Design System
struct AppTheme {
    static let sageGreen = Color(red: 0.61, green: 0.69, blue: 0.58)
    static let dustyBlue = Color(red: 0.62, green: 0.71, blue: 0.82)
    static let deepNavy = Color(red: 0.11, green: 0.18, blue: 0.28)
    static let mutedLavender = Color(red: 0.67, green: 0.67, blue: 0.82)
    static let background = Color(red: 0.96, green: 0.96, blue: 0.94)
    static let softText = Color(red: 0.2, green: 0.2, blue: 0.2)
    
    static let slowAnimation = Animation.easeInOut(duration: 0.8)
    static let liquidAnimation = Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true)
}
