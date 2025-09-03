import SwiftUI
import UIKit

// MARK: - Crystal Animation Engine Implementation for Plinksy Shardfall

class PlinksyCrystalAnimationEngine {
    static let shared = PlinksyCrystalAnimationEngine()
    
    private init() {}
    
    func createCrystalShimmerEffect() -> Animation {
        return Animation.easeInOut(duration: 1.8).repeatForever(autoreverses: true)
    }
    
    func createShardGlimmer() -> Animation {
        return Animation.linear(duration: 3.0).repeatForever(autoreverses: false)
    }
    
    func createPrismPulseEffect() -> Animation {
        return Animation.easeInOut(duration: 1.7).repeatForever(autoreverses: true)
    }
}

// MARK: - Crystal Particle System

struct PlinksyCrystalParticle {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let opacity: Double
    let scale: CGFloat
    
    init(x: CGFloat, y: CGFloat, opacity: Double = 0.9, scale: CGFloat = 1.0) {
        self.x = x
        self.y = y
        self.opacity = opacity
        self.scale = scale
    }
}

class PlinksyCrystalParticleSystem: ObservableObject {
    @Published var crystalParticles: [PlinksyCrystalParticle] = []
    
    func generateCrystalParticles(count: Int, width: CGFloat, height: CGFloat) {
        crystalParticles = (0..<count).map { _ in
            PlinksyCrystalParticle(
                x: CGFloat.random(in: 0...width),
                y: CGFloat.random(in: 0...height),
                opacity: Double.random(in: 0.4...1.0),
                scale: CGFloat.random(in: 0.6...1.8)
            )
        }
    }
    
    func updateCrystalParticlePositions() {
        crystalParticles = crystalParticles.map { particle in
            PlinksyCrystalParticle(
                x: particle.x + CGFloat.random(in: -2.5...2.5),
                y: particle.y + CGFloat.random(in: -1.5...1.5),
                opacity: max(0.2, particle.opacity - 0.008),
                scale: particle.scale
            )
        }
    }
}

// MARK: - Crystal Transition Effect

struct PlinksyCrystalTransitionEffect: ViewModifier {
    let isCrystalActive: Bool
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isCrystalActive ? 1.0 : 0.85)
            .opacity(isCrystalActive ? 1.0 : 0.7)
            .animation(PlinksyCrystalAnimationEngine.shared.createCrystalShimmerEffect(), value: isCrystalActive)
    }
}
