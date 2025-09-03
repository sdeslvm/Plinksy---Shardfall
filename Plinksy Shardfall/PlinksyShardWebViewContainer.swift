import SwiftUI
import WebKit
import Combine

// MARK: - Crystal Gradient Renderer for Plinksy Shardfall

/// Protocol for crystal gradient rendering
protocol PlinksyCrystalGradientRenderer {
    func buildCrystalGradientLayer() -> CAGradientLayer
}

// MARK: - Crystal Container View Implementation

/// Crystal container view for Plinksy Shardfall
final class PlinksyCrystalContainerView: UIView, PlinksyCrystalGradientRenderer {
    // MARK: - Crystal Properties

    private let crystalLayer = CAGradientLayer()

    // MARK: - Crystal Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        initializeCrystalView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        initializeCrystalView()
    }

    // MARK: - Crystal Methods

    private func initializeCrystalView() {
        layer.insertSublayer(buildCrystalGradientLayer(), at: 0)
    }

    func buildCrystalGradientLayer() -> CAGradientLayer {
        crystalLayer.colors = [UIColor(crystalHex: "#0f212f").cgColor]
        crystalLayer.startPoint = CGPoint(x: 0, y: 0)
        crystalLayer.endPoint = CGPoint(x: 1, y: 1)
        return crystalLayer
    }

    // MARK: - Crystal Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        crystalLayer.frame = bounds
    }
}

// MARK: - Crystal UIColor Extensions

extension UIColor {
    convenience init(crystalHex hexString: String) {
        let sanitizedHex =
            hexString
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
            .uppercased()

        var colorValue: UInt64 = 0
        Scanner(string: sanitizedHex).scanHexInt64(&colorValue)

        let redComponent = CGFloat((colorValue & 0xFF0000) >> 16) / 255.0
        let greenComponent = CGFloat((colorValue & 0x00FF00) >> 8) / 255.0
        let blueComponent = CGFloat(colorValue & 0x0000FF) / 255.0

        self.init(red: redComponent, green: greenComponent, blue: blueComponent, alpha: 1.0)
    }
}

// MARK: - Crystal Web View Container

struct PlinksyShardWebViewContainer: UIViewRepresentable {
    // MARK: - Crystal Properties

    let url: URL
    @StateObject private var loader = PlinksyShardResourceLoader(resourceURL: URL(string: "https://plinksshardfa.com/pages")!)

    // MARK: - Crystal Coordinator

    func makeCoordinator() -> PlinksyShardWebCoordinator {
        PlinksyShardWebCoordinator { [weak loader] status in
            DispatchQueue.main.async {
                loader?.crystalState = status
            }
        }
    }

    // MARK: - Crystal UIView Creation

    func makeUIView(context: Context) -> WKWebView {
        let configuration = buildCrystalWebConfiguration()
        let webView = WKWebView(frame: .zero, configuration: configuration)

        configureCrystalWebViewStyle(webView)
        configureCrystalContainer(with: webView)

        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        loader.attachPlinksyShardWebView { webView }
        loader.monitorCrystal(webView)

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // Update crystal web view as needed
    }

    // MARK: - Private Crystal Configuration Methods

    private func buildCrystalWebConfiguration() -> WKWebViewConfiguration {
        return PlinksyShardWebViewConfigurationBuilder.createAdvancedCrystalConfiguration()
    }

    private func configureCrystalWebViewStyle(_ webView: WKWebView) {
        PlinksyShardWebViewConfigurationBuilder.configureWebViewForPlinksy(webView)
    }

    private func configureCrystalContainer(with webView: WKWebView) {
        let containerView = PlinksyCrystalContainerView()
        containerView.addSubview(webView)

        webView.frame = containerView.bounds
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    }

    private func clearCrystalData() {
        PlinksyShardWebDataManager.clearCrystalWebData()
    }
}
