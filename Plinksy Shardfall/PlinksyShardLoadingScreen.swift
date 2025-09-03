import SwiftUI

// MARK: - Crystal Loading Screen Implementation for Plinksy Shardfall

protocol CrystalProgressDisplayable {
    var crystalProgressPercentage: Int { get }
}

protocol CrystalBackgroundProviding {
    associatedtype CrystalBackgroundContent: View
    func makeCrystalBackground() -> CrystalBackgroundContent
}

// MARK: - Plinksy Shard Loading Overlay

struct PlinksyShardLoadingOverlay: View, CrystalProgressDisplayable {
    @StateObject private var crystalThemeEngine = PlinksyCrystalThemeEngine.shared
    let crystalProgress: Double
    @State private var crystalPulse = false
    @State private var shardRotation: Double = 0
    @State private var prismScale: CGFloat = 1.0
    @State private var logoRotation: Double = 0
    var crystalProgressPercentage: Int { Int(crystalProgress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Dark crystal background gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.plinksyCrystalTheme(hex: "#0f212f"),
                        Color.plinksyCrystalTheme(hex: "#1a2f3f"),
                        Color.plinksyCrystalTheme(hex: "#0a1a26")
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea(.all)
                
                // Pinball crystal particles
                ForEach(0..<8, id: \.self) { index in
                    PinballCrystal(index: index)
                }
                
                // Energy orbs
                ForEach(0..<5, id: \.self) { index in
                    EnergyOrb(index: index)
                }

                // Adaptive layout for portrait and landscape
                if geo.size.width > geo.size.height {
                    // Landscape orientation
                    HStack {
                        Spacer()
                        
                        // Ball on the left
                        Image("ball")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: min(geo.size.width * 0.25, geo.size.height * 0.4))
                            .rotationEffect(.degrees(logoRotation))
                            .shadow(color: crystalThemeEngine.getPrimaryCrystalColor().opacity(0.5), radius: 25, y: 10)
                            .onAppear {
                                withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                                    logoRotation = 360
                                }
                            }
                        
                        Spacer().frame(width: 80)
                        
                        // Logo section on the right
                        VStack(spacing: 30) {
                            Image("logo")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(height: 60)
                                .shadow(color: crystalThemeEngine.getPrimaryCrystalColor(), radius: 8)
                            
                            // Removed progress bar
                            
                            // Removed percentage text
                        }
                        .frame(maxWidth: geo.size.width * 0.4)
                        
                        Spacer()
                    }
                } else {
                    // Portrait orientation
                    VStack {
                        Spacer()
                        
                        // Ball at the top
                        Image("ball")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: min(geo.size.width * 0.4, 200), height: min(geo.size.width * 0.4, 200))
                            .rotationEffect(.degrees(logoRotation))
                            .shadow(color: crystalThemeEngine.getPrimaryCrystalColor().opacity(0.5), radius: 25, y: 10)
                            .onAppear {
                                withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                                    logoRotation = 360
                                }
                            }
                        
                        Spacer().frame(height: 60)
                        
                        // Logo section at the bottom
                        VStack(spacing: 25) {
                            Image("logo")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(height: 50)
                                .shadow(color: crystalThemeEngine.getPrimaryCrystalColor(), radius: 8)
                            
                            // Removed progress bar
                            
                            // Removed percentage text
                        }
                        
                        Spacer()
                    }
                }
            }
        }
    }
}

// MARK: - Crystal Progress Bar

struct CrystalProgressBar: View {
    let progress: Double
    @StateObject private var crystalTheme = PlinksyCrystalThemeEngine.shared
    @State private var shimmerOffset: CGFloat = -1
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background track
                RoundedRectangle(cornerRadius: 8)
                    .fill(crystalTheme.getPrimaryCrystalColor().opacity(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(crystalTheme.getSecondaryCrystalColor().opacity(0.5), lineWidth: 1)
                    )
                
                // Progress fill
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                crystalTheme.getPrimaryCrystalColor(),
                                crystalTheme.getSecondaryCrystalColor()
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * CGFloat(progress))
                    .overlay(
                        // Shimmer effect
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.clear,
                                        crystalTheme.getAccentCrystalColor().opacity(0.6),
                                        Color.clear
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .offset(x: shimmerOffset * geometry.size.width)
                            .onAppear {
                                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                                    shimmerOffset = 1
                                }
                            }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                // Pulsing crystal core with yellow accents
                ZStack {
                    // Outer pulse ring
                    Circle()
                        .stroke(
                            Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.accentYellow).opacity(0.8),
                            lineWidth: 4
                        )
                        .frame(width: 80, height: 80)
                        .scaleEffect(1.5)
                        .opacity(0.6)
                        .animation(.easeInOut(duration: 1.5).repeatForever(), value: progress)
                    
                    // Inner core
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.accentYellow),
                                    Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.accentOrange),
                                    Color.plinksyCrystalTheme(hex: "#0f212f")
                                ],
                                center: .center,
                                startRadius: 5,
                                endRadius: 25
                            )
                        )
                        .frame(width: 50, height: 50)
                        .scaleEffect(1.2)
                        .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: progress)
                }
            }
        }
    }
}

// MARK: - Pinball Crystal Animation

struct PinballCrystal: View {
    let index: Int
    @State private var position: CGPoint = CGPoint(x: 0, y: 0)
    @State private var velocity: CGPoint = CGPoint(x: 0, y: 0)
    @State private var rotation: Double = 0
    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 1.0
    
    var body: some View {
        Diamond()
            .fill(
                RadialGradient(
                    colors: [
                        Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.accentYellow).opacity(0.9),
                        Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.accentOrange).opacity(0.8),
                        Color.plinksyCrystalTheme(hex: "#0f212f").opacity(0.5)
                    ],
                    center: .center,
                    startRadius: 2,
                    endRadius: 12
                )
            )
            .frame(width: CGFloat.random(in: 12...20), height: CGFloat.random(in: 12...20))
            .rotationEffect(.degrees(rotation))
            .scaleEffect(scale)
            .opacity(opacity)
            .position(position)
            .onAppear {
                startPinballAnimation()
            }
    }
    
    private func startPinballAnimation() {
        position = CGPoint(
            x: CGFloat.random(in: 50...300),
            y: CGFloat.random(in: 100...600)
        )
        velocity = CGPoint(
            x: CGFloat.random(in: -3...3),
            y: CGFloat.random(in: -4...4)
        )
        
        animatePinball()
    }
    
    private func animatePinball() {
        withAnimation(.linear(duration: 0.016)) {
            position.x += velocity.x
            position.y += velocity.y
            
            if position.x <= 10 || position.x >= 340 {
                velocity.x *= -0.8
            }
            if position.y <= 50 || position.y >= 650 {
                velocity.y *= -0.8
            }
            
            position.x = max(10, min(340, position.x))
            position.y = max(50, min(650, position.y))
            
            velocity.y += 0.1
            
            rotation += Double.random(in: -5...5)
            scale = CGFloat.random(in: 0.8...1.2)
            opacity = Double.random(in: 0.6...1.0)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.016) {
            animatePinball()
        }
    }
}

// MARK: - Energy Orb Animation

struct EnergyOrb: View {
    let index: Int
    @State private var position: CGPoint = CGPoint(x: 175, y: 400)
    @State private var targetPosition: CGPoint = CGPoint(x: 175, y: 400)
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0.8
    
    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.accentYellow).opacity(0.9),
                        Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.accentOrange).opacity(0.7),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: 25
                )
            )
            .frame(width: 50, height: 50)
            .scaleEffect(scale)
            .opacity(opacity)
            .position(position)
            .blur(radius: 2)
            .onAppear {
                startOrbAnimation()
            }
    }
    
    private func startOrbAnimation() {
        let delay = Double(index) * 0.5
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            animateOrb()
        }
    }
    
    private func animateOrb() {
        targetPosition = CGPoint(
            x: CGFloat.random(in: 50...300),
            y: CGFloat.random(in: 100...600)
        )
        
        withAnimation(.easeInOut(duration: Double.random(in: 2...4))) {
            position = targetPosition
            scale = CGFloat.random(in: 0.3...1.5)
            opacity = Double.random(in: 0.4...1.0)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 2...4)) {
            animateOrb()
        }
    }
}

// MARK: - Entry Screen

struct PlinksyShardEntryScreen: View {
    @StateObject var loader: PlinksyShardResourceLoader
    
    var body: some View {
        ZStack {
            if loader.isLoading {
                PlinksyShardLoadingOverlay(crystalProgress: loader.loadingProgress)
            } else {
                PlinksyShardWebViewContainer(url: loader.plinksyEndpoint)
            }
        }
        .onAppear {
            loader.startLoading()
        }
    }
}
