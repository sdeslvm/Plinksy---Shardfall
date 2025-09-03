import Foundation
import SwiftUI
import UIKit

// MARK: - Crystal Theme Engine Implementation for Plinksy Shardfall

class PlinksyCrystalThemeEngine: ObservableObject {
    static let shared = PlinksyCrystalThemeEngine()
    
    @Published var currentCrystalTheme: PlinksyCrystalTheme = .prismShard
    @Published var isDarkCrystalMode: Bool = false
    
    enum PlinksyCrystalTheme: String, CaseIterable {
        case prismShard = "prism_shard"
        case amethystFall = "amethyst_fall"
        case crystalCore = "crystal_core"
        case shardStorm = "shard_storm"
        
        var displayName: String {
            switch self {
            case .prismShard: return "Prism Shard"
            case .amethystFall: return "Amethyst Fall"
            case .crystalCore: return "Crystal Core"
            case .shardStorm: return "Shard Storm"
            }
        }
        
        var primaryCrystalColor: String {
            switch self {
            case .prismShard: return "#0f212f"
            case .amethystFall: return "#1a2f3f"
            case .crystalCore: return "#0a1a26"
            case .shardStorm: return "#2a3f4f"
            }
        }
        
        var secondaryCrystalColor: String {
            switch self {
            case .prismShard: return "#3f5f7f"
            case .amethystFall: return "#4f6f8f"
            case .crystalCore: return "#2a3f4f"
            case .shardStorm: return "#1a2f3f"
            }
        }
        
        var accentCrystalColor: String {
            switch self {
            case .prismShard: return "#6f8faf"
            case .amethystFall: return "#5f7f9f"
            case .crystalCore: return "#4f6f8f"
            case .shardStorm: return "#3f5f7f"
            }
        }
    }
    
    private init() {
        loadCrystalThemeSettings()
    }
    
    private func loadCrystalThemeSettings() {
        if let themeString = UserDefaults.standard.string(forKey: "PlinksyCrystalCurrentTheme"),
           let theme = PlinksyCrystalTheme(rawValue: themeString) {
            currentCrystalTheme = theme
        }
        isDarkCrystalMode = UserDefaults.standard.bool(forKey: "PlinksyCrystalDarkMode")
    }
    
    func saveCrystalThemeSettings() {
        UserDefaults.standard.set(currentCrystalTheme.rawValue, forKey: "PlinksyCrystalCurrentTheme")
        UserDefaults.standard.set(isDarkCrystalMode, forKey: "PlinksyCrystalDarkMode")
    }
    
    func setCrystalTheme(_ theme: PlinksyCrystalTheme) {
        currentCrystalTheme = theme
        saveCrystalThemeSettings()
    }
    
    func toggleCrystalDarkMode() {
        isDarkCrystalMode.toggle()
        saveCrystalThemeSettings()
    }
    
    func getPrimaryCrystalColor() -> Color {
        return Color.plinksyCrystalTheme(hex: currentCrystalTheme.primaryCrystalColor)
    }
    
    func getSecondaryCrystalColor() -> Color {
        return Color.plinksyCrystalTheme(hex: currentCrystalTheme.secondaryCrystalColor)
    }
    
    func getAccentCrystalColor() -> Color {
        return Color.plinksyCrystalTheme(hex: currentCrystalTheme.accentCrystalColor)
    }
    
    func getCrystalBackgroundGradient() -> LinearGradient {
        return LinearGradient(
            gradient: Gradient(colors: [
                getPrimaryCrystalColor().opacity(0.8),
                getSecondaryCrystalColor().opacity(0.6)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
