import Foundation
import WebKit

class PlinksyShardWebCoordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
    private let crystalCallback: (PlinksyShardWebStatus) -> Void
    private var crystalDidStart = false

    init(onCrystalStatus: @escaping (PlinksyShardWebStatus) -> Void) {
        self.crystalCallback = onCrystalStatus
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        if !crystalDidStart { crystalCallback(.crystalProgressing(progress: 0.0)) }
    }

    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        crystalDidStart = false
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        crystalCallback(.crystalFinished)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        crystalCallback(.crystalFailure(reason: error.localizedDescription))
    }

    func webView(
        _ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        crystalCallback(.crystalFailure(reason: error.localizedDescription))
    }

    func webView(
        _ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        if navigationAction.navigationType == .other && webView.url != nil {
            crystalDidStart = true
        }
        decisionHandler(.allow)
    }

    // MARK: - WKUIDelegate Crystal Implementation

    func webView(
        _ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin,
        initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType,
        decisionHandler: @escaping (WKPermissionDecision) -> Void
    ) {
        // Automatically grant access to camera and microphone for crystal experience
        decisionHandler(.grant)
    }

    @available(iOS 15.0, *)
    func webView(
        _ webView: WKWebView,
        requestDeviceOrientationAndMotionPermissionFor origin: WKSecurityOrigin,
        initiatedByFrame frame: WKFrameInfo,
        decisionHandler: @escaping (WKPermissionDecision) -> Void
    ) {
        decisionHandler(.grant)
    }

    func webView(
        _ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void
    ) {
        completionHandler()
    }

    func webView(
        _ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
        initiatedByFrame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void
    ) {
        completionHandler(true)
    }
}
