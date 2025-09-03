import Combine
import SwiftUI
import WebKit

// MARK: - Crystal Resource Loading Protocols

/// Protocol for managing crystal web loading state
protocol CrystalWebLoadable: AnyObject {
    var crystalState: PlinksyShardWebStatus { get set }
    func setCrystalConnectivity(_ available: Bool)
}

/// Protocol for monitoring crystal loading progress
protocol CrystalProgressMonitoring {
    func observeCrystalProgression()
    func monitorCrystal(_ webView: WKWebView)
}

// MARK: - Main Crystal Web View Loader

/// Class for managing crystal web view loading and state for Plinksy Shardfall
final class PlinksyShardResourceLoader: NSObject, ObservableObject, CrystalWebLoadable, CrystalProgressMonitoring {
    // MARK: - Crystal Properties

    @Published var crystalState: PlinksyShardWebStatus = .crystalStandby
    @Published var isLoading: Bool = false
    @Published var loadingProgress: Double = 0.0

    let plinksyEndpoint: URL
    private var crystalSubscriptions = Set<AnyCancellable>()
    private var shardProgressStream = PassthroughSubject<Double, Never>()
    private var crystalViewFactory: (() -> WKWebView)?

    // MARK: - Crystal Initialization

    init(resourceURL: URL) {
        self.plinksyEndpoint = resourceURL
        super.init()
        observeCrystalProgression()
    }

    // MARK: - Public Crystal Methods

    /// Start loading process
    func startLoading() {
        isLoading = true
        loadingProgress = 0.0
        
        // Simulate loading progress
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            self.loadingProgress += 0.02
            if self.loadingProgress >= 1.0 {
                self.loadingProgress = 1.0
                self.isLoading = false
                timer.invalidate()
            }
        }
    }

    /// Attach crystal web view to loader
    func attachPlinksyShardWebView(factory: @escaping () -> WKWebView) {
        crystalViewFactory = factory
        initiateCrystalLoad()
    }

    /// Set crystal connectivity availability
    func setCrystalConnectivity(_ available: Bool) {
        switch (available, crystalState) {
        case (true, .crystalNoConnection):
            initiateCrystalLoad()
        case (false, _):
            crystalState = .crystalNoConnection
        default:
            break
        }
    }

    // MARK: - Private Crystal Loading Methods

    /// Start crystal web view loading
    private func initiateCrystalLoad() {
        guard let webView = crystalViewFactory?() else { return }

        let request = URLRequest(url: plinksyEndpoint, timeoutInterval: 15)
        crystalState = .crystalProgressing(progress: 0)

        webView.navigationDelegate = self
        webView.load(request)
        monitorCrystalProgress(webView)
    }

    // MARK: - Crystal Monitoring Methods

    /// Observe crystal loading progress
    func observeCrystalProgression() {
        startCrystalProgressMonitoring()
    }
    
    private func startCrystalProgressMonitoring() {
        shardProgressStream
            .removeDuplicates()
            .sink { [weak self] progress in
                guard let self else { return }
                self.crystalState = progress < 1.0 ? .crystalProgressing(progress: progress) : .crystalFinished
            }
            .store(in: &crystalSubscriptions)
    }

    /// Monitor crystal web view progress
    func monitorCrystal(_ webView: WKWebView) {
        monitorCrystalProgress(webView)
    }
    
    private func monitorCrystalProgress(_ webView: WKWebView) {
        webView.publisher(for: \.estimatedProgress)
            .sink { [weak self] progress in
                self?.shardProgressStream.send(progress)
            }
            .store(in: &crystalSubscriptions)
    }
}

// MARK: - Crystal Navigation Handling Extension

extension PlinksyShardResourceLoader: WKNavigationDelegate {
    /// Handle crystal navigation errors
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handleCrystalNavigationError(error)
    }

    /// Handle crystal provisional navigation errors
    func webView(
        _ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        handleCrystalNavigationError(error)
    }

    // MARK: - Private Crystal Error Handling Methods

    /// General crystal navigation error handling method
    private func handleCrystalNavigationError(_ error: Error) {
        crystalState = .crystalFailure(reason: error.localizedDescription)
    }
}

// MARK: - Crystal Extensions for Enhanced Functionality

extension PlinksyShardResourceLoader {
    /// Create crystal loader with safe URL
    convenience init?(urlString: String) {
        guard let url = URL(string: urlString) else { return nil }
        self.init(resourceURL: url)
    }
}
