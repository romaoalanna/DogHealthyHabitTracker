import SwiftUI

enum DogTheme {
    // Primary Colors
    static let primaryGreen = Color(red: 0.16, green: 0.65, blue: 0.44)
    static let darkGreen = Color(red: 0.10, green: 0.45, blue: 0.30)
    static let softGreen = Color(red: 0.90, green: 0.97, blue: 0.93)
    
    static let primaryBlue = Color(red: 0.18, green: 0.52, blue: 0.89)
    static let darkBlue = Color(red: 0.12, green: 0.35, blue: 0.65)
    static let softBlue = Color(red: 0.91, green: 0.95, blue: 0.99)
    
    // Accent Colors
    static let accentOrange = Color(red: 0.90, green: 0.41, blue: 0.09)
    static let darkOrange = Color(red: 0.72, green: 0.27, blue: 0.02)
    static let softOrange = Color(red: 1.00, green: 0.94, blue: 0.87)
    
    // Richer Palette
    static let purpleAccent = Color(red: 0.53, green: 0.33, blue: 0.82)
    static let softPurple = Color(red: 0.94, green: 0.91, blue: 0.98)
    static let tealAccent = Color(red: 0.00, green: 0.66, blue: 0.59)
    static let softTeal = Color(red: 0.88, green: 0.97, blue: 0.96)
    static let coralAccent = Color(red: 0.96, green: 0.42, blue: 0.38)
    static let softCoral = Color(red: 0.99, green: 0.91, blue: 0.90)
    static let amberGold = Color(red: 0.95, green: 0.70, blue: 0.10)
    static let softAmber = Color(red: 0.99, green: 0.96, blue: 0.88)
    
    // Gender Colors (Salmon Pink for Female)
    static let salmonPink = Color(red: 0.98, green: 0.48, blue: 0.53)
    static let softSalmonPink = Color(red: 1.00, green: 0.92, blue: 0.94)
    
    // Backgrounds & Neutrals
    static let pureWhite = Color.white
    static let backgroundWhite = Color(red: 0.94, green: 0.97, blue: 0.99) // Light blue tint
    static let cardBackground = Color.white
    static let subtleGray = Color(uiColor: .systemGray5)
    static let textSecondary = Color(uiColor: .secondaryLabel)
    
    // Gradients
    static let greenBlueGradient = LinearGradient(
        colors: [primaryGreen, primaryBlue],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let orangeGradient = LinearGradient(
        colors: [accentOrange, Color(red: 1.0, green: 0.65, blue: 0.25)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let softHeaderGradient = LinearGradient(
        colors: [softGreen.opacity(0.7), softBlue.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
