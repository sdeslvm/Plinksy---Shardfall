import SwiftUI

// MARK: - Crystal Logo Animation Implementation for Plinksy Shardfall

struct PlinksyShardLogoAnimation: View {
    @State private var isCrystalAnimating = false
    @State private var shardRotationAngle: Double = 0
    @State private var crystalScale: CGFloat = 0.5
    @State private var prismOpacity: Double = 0
    @State private var crystalOffset: CGFloat = 0
    @State private var shardPulseScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            // Crystal background particles
            ForEach(0..<25, id: \.self) { index in
                Circle()
                    .fill(Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.lightDark))
                    .frame(width: CGFloat.random(in: 3...8))
                    .position(
                        x: CGFloat.random(in: 0...350),
                        y: CGFloat.random(in: 0...650)
                    )
                    .opacity(isCrystalAnimating ? 0.7 : 0)
                    .animation(
                        Animation.easeInOut(duration: Double.random(in: 2.5...5))
                            .repeatForever(autoreverses: true)
                            .delay(Double.random(in: 0...2.5)),
                        value: isCrystalAnimating
                    )
            }
            
            VStack(spacing: 25) {
                // Main crystal logo
                ZStack {
                    // Outer crystal ring
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.primaryDark),
                                    Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.secondaryDark)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 10
                        )
                        .frame(width: 130, height: 130)
                        .scaleEffect(shardPulseScale)
                        .animation(
                            Animation.easeInOut(duration: 2.2)
                                .repeatForever(autoreverses: true),
                            value: shardPulseScale
                        )
                    
                    // Inner crystal hexagon
                    Hexagon()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.accentDark),
                                    Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.highlightDark)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 6
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(shardRotationAngle))
                    
                    // Central crystal icon
                    ZStack {
                        // Crystal background
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.lightDark),
                                        Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.primaryDark)
                                    ],
                                    center: .center,
                                    startRadius: 12,
                                    endRadius: 55
                                )
                            )
                            .frame(width: 110, height: 110)
                        
                        // Crystal shard icon from Assets
                        Image("PlinksyShardLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 70, height: 70)
                            .rotationEffect(.degrees(-shardRotationAngle * 0.5))
                            .scaleEffect(crystalScale)
                    }
                }
                .scaleEffect(crystalScale)
                .opacity(prismOpacity)
                
                // App name
                VStack(spacing: 8) {
                    Text("Plinksy")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.darkBlue))
                        .offset(x: crystalOffset)
                    
                    Text("Shardfall")
                        .font(.system(size: 26, weight: .medium, design: .rounded))
                        .foregroundColor(Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.secondaryDark))
                        .offset(x: -crystalOffset)
                }
                .opacity(prismOpacity)
                
                // Crystal loading indicator
                HStack(spacing: 10) {
                    ForEach(0..<4) { index in
                        Diamond()
                            .fill(Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.primaryDark))
                            .frame(width: 14, height: 14)
                            .scaleEffect(isCrystalAnimating ? 1.3 : 0.7)
                            .animation(
                                Animation.easeInOut(duration: 0.7)
                                    .repeatForever(autoreverses: true)
                                    .delay(Double(index) * 0.25),
                                value: isCrystalAnimating
                            )
                    }
                }
                .opacity(prismOpacity)
            }
        }
        .onAppear {
            startCrystalAnimation()
        }
    }
    
    private func startCrystalAnimation() {
        // Initial appearance animation
        withAnimation(.easeOut(duration: 1.2)) {
            prismOpacity = 1.0
            crystalScale = 1.0
        }
        
        // Crystal rotation animation
        withAnimation(.linear(duration: 10.0).repeatForever(autoreverses: false)) {
            shardRotationAngle = 360
        }
        
        // Crystal pulse animation
        withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
            shardPulseScale = 1.15
        }
        
        // Crystal text sway animation
        withAnimation(.easeInOut(duration: 3.5).repeatForever(autoreverses: true)) {
            crystalOffset = 12
        }
        
        // Activate crystal loading indicators
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            isCrystalAnimating = true
        }
    }
}

// MARK: - Custom Crystal Shapes

struct Hexagon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        for i in 0..<6 {
            let angle = Double(i) * .pi / 3
            let point = CGPoint(
                x: center.x + radius * CGFloat(cos(angle)),
                y: center.y + radius * sin(angle)
            )
            
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let width = rect.width / 2
        let height = rect.height / 2
        
        path.move(to: CGPoint(x: center.x, y: center.y - height))
        path.addLine(to: CGPoint(x: center.x + width, y: center.y))
        path.addLine(to: CGPoint(x: center.x, y: center.y + height))
        path.addLine(to: CGPoint(x: center.x - width, y: center.y))
        path.closeSubpath()
        
        return path
    }
}

struct PlinksyShardSplashScreen: View {
    @State private var showMainApp = false
    @State private var crystalAnimationComplete = false
    
    var body: some View {
        ZStack {
            // Crystal background gradient
            LinearGradient(
                colors: [
                    Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.darkBlue),
                    Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.primaryDark),
                    Color.plinksyCrystalTheme(hex: PlinksyCrystalColorPalette.lightDark)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            if !showMainApp {
                PlinksyShardLogoAnimation()
                    .transition(.asymmetric(
                        insertion: .scale.combined(with: .opacity),
                        removal: .scale.combined(with: .opacity)
                    ))
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 4.5) {
                withAnimation(.easeInOut(duration: 1.2)) {
                    showMainApp = true
                }
            }
        }
    }
}

#Preview {
    PlinksyShardSplashScreen()
}
