import Foundation
import SwiftUI

struct PlinksyShardInitialView: View {
    @StateObject private var crystalThemeEngine = PlinksyCrystalThemeEngine.shared
    @StateObject private var shardAudioManager = PlinksyShardAudioManager.shared
    @StateObject private var vibrationManager = PlinksyVibrationManager.shared
    @State private var showSplash = true
    
    private var plinksyGameEndpoint: URL { URL(string: "https://plinksshardfa.com/pages")! }

    var body: some View {
        ZStack {
            if showSplash {
                PlinksyShardLogoAnimation()
                    .transition(.asymmetric(
                        insertion: .scale.combined(with: .opacity),
                        removal: .scale.combined(with: .opacity)
                    ))
            } else {
                // Static crystal background
                Color.plinksyCrystalTheme(hex: "#0f212f")
                    .ignoresSafeArea()
                
                PlinksyShardEntryScreen(loader: .init(resourceURL: plinksyGameEndpoint))
            }
        }
        .onAppear {
            vibrationManager.crystalSuccess()
            
            // Show splash screen for 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeInOut(duration: 1.0)) {
                    showSplash = false
                }
            }
        }
    }
}

#Preview {
    PlinksyShardInitialView()
}
