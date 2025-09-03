import Foundation
import UIKit

// MARK: - Crystal Error Handler Implementation for Plinksy Shardfall

class PlinksyCrystalErrorHandler: ObservableObject {
    static let shared = PlinksyCrystalErrorHandler()
    
    @Published var currentCrystalError: PlinksyCrystalError?
    @Published var crystalErrorHistory: [PlinksyCrystalErrorLog] = []
    
    private let crystalAnalytics = PlinksyCrystalAnalytics.shared
    private let crystalVibrations = PlinksyVibrationManager.shared
    
    enum PlinksyCrystalError: LocalizedError, Equatable {
        case crystalNetworkUnavailable
        case invalidCrystalGameData
        case crystalSecurityValidationFailed
        case prismWebViewLoadFailed(String)
        case crystalAudioInitializationFailed
        case crystalPermissionDenied(String)
        case unexpectedCrystalError(String)
        
        var errorDescription: String? {
            switch self {
            case .crystalNetworkUnavailable:
                return "Crystal network unavailable. Check your internet connection."
            case .invalidCrystalGameData:
                return "Invalid crystal game data. Try restarting the app."
            case .crystalSecurityValidationFailed:
                return "Crystal security validation failed. Contact support."
            case .prismWebViewLoadFailed(let details):
                return "Failed to load crystal game: \(details)"
            case .crystalAudioInitializationFailed:
                return "Failed to initialize crystal audio system."
            case .crystalPermissionDenied(let permission):
                return "Access to \(permission) denied. Check app settings."
            case .unexpectedCrystalError(let message):
                return "Unexpected crystal error: \(message)"
            }
        }
        
        var crystalRecoverySuggestion: String? {
            switch self {
            case .crystalNetworkUnavailable:
                return "Check Wi-Fi or cellular connection and try again."
            case .invalidCrystalGameData:
                return "Restart the app or reinstall it."
            case .crystalSecurityValidationFailed:
                return "Make sure the app is updated to the latest version."
            case .prismWebViewLoadFailed:
                return "Check internet connection and try again."
            case .crystalAudioInitializationFailed:
                return "Restart the app or check audio settings."
            case .crystalPermissionDenied:
                return "Go to Settings > Privacy and grant necessary permissions."
            case .unexpectedCrystalError:
                return "Restart the app. If problem persists, contact support."
            }
        }
    }
    
    struct PlinksyCrystalErrorLog: Codable, Identifiable {
        let id = UUID()
        let timestamp: Date
        let error: String
        let context: String
        let crystalDeviceInfo: String
        
        init(error: PlinksyCrystalError, context: String = "") {
            self.timestamp = Date()
            self.error = error.localizedDescription
            self.context = context
            self.crystalDeviceInfo = "\(UIDevice.current.model) - iOS \(UIDevice.current.systemVersion)"
        }
    }
    
    private init() {}
    
    func handleCrystalError(_ error: PlinksyCrystalError, context: String = "") {
        DispatchQueue.main.async {
            self.currentCrystalError = error
            
            let errorLog = PlinksyCrystalErrorLog(error: error, context: context)
            self.crystalErrorHistory.append(errorLog)
            
            // Keep only last 60 crystal errors
            if self.crystalErrorHistory.count > 60 {
                self.crystalErrorHistory.removeFirst()
            }
            
            // Record crash in crystal analytics
            let nsError = NSError(domain: "PlinksyCrystalErrorDomain", 
                                code: self.getCrystalErrorCode(for: error), 
                                userInfo: [NSLocalizedDescriptionKey: error.localizedDescription])
            self.crystalAnalytics.recordCrystalCrash(error: nsError, stackTrace: context)
            
            // Provide crystal haptic feedback
            self.crystalVibrations.crystalError()
        }
    }
    
    private func getCrystalErrorCode(for error: PlinksyCrystalError) -> Int {
        switch error {
        case .crystalNetworkUnavailable: return 2001
        case .invalidCrystalGameData: return 2002
        case .crystalSecurityValidationFailed: return 2003
        case .prismWebViewLoadFailed: return 2004
        case .crystalAudioInitializationFailed: return 2005
        case .crystalPermissionDenied: return 2006
        case .unexpectedCrystalError: return 2999
        }
    }
    
    func clearCurrentCrystalError() {
        currentCrystalError = nil
    }
    
    func clearCrystalErrorHistory() {
        crystalErrorHistory.removeAll()
    }
    
    func getCrystalErrorReport() -> String {
        let recentErrors = crystalErrorHistory.suffix(12)
        var report = "Plinksy Shardfall Crystal Error Report\n"
        report += "======================================\n"
        report += "Recent Crystal Errors (\(recentErrors.count)):\n\n"
        
        for errorLog in recentErrors {
            report += "[\(errorLog.timestamp)] \(errorLog.error)\n"
            if !errorLog.context.isEmpty {
                report += "Context: \(errorLog.context)\n"
            }
            report += "Device: \(errorLog.crystalDeviceInfo)\n\n"
        }
        
        return report
    }
}
