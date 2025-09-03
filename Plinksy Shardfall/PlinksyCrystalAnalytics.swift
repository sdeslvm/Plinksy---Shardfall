import Foundation
import UIKit

// MARK: - Crystal Analytics Implementation for Plinksy Shardfall

class PlinksyCrystalAnalytics: ObservableObject {
    static let shared = PlinksyCrystalAnalytics()
    
    @Published var crystalSessionStartTime: Date = Date()
    @Published var shardfallPlayTime: TimeInterval = 0
    @Published var totalCrystalLaunches: Int = 0
    @Published var prismCrashReports: [PlinksyCrystalCrashReport] = []
    
    private let plinksyDefaults = UserDefaults.standard
    private let crystalSecurityLayer = PlinksyCrystalSecurityLayer.shared
    
    struct PlinksyCrystalCrashReport: Codable {
        let timestamp: Date
        let errorDescription: String
        let stackTrace: String
        let crystalDeviceInfo: PlinksyCrystalDeviceInfo
    }
    
    struct PlinksyCrystalDeviceInfo: Codable {
        let deviceModel: String
        let systemVersion: String
        let appVersion: String
        let memoryUsage: UInt64
        
        init() {
            self.deviceModel = UIDevice.current.model
            self.systemVersion = UIDevice.current.systemVersion
            self.appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "3.0"
            self.memoryUsage = PlinksyCrystalAnalytics.getCrystalMemoryUsage()
        }
    }
    
    private init() {
        loadCrystalAnalyticsData()
        incrementCrystalLaunchCount()
    }
    
    private func loadCrystalAnalyticsData() {
        totalCrystalLaunches = plinksyDefaults.integer(forKey: "PlinksyCrystalTotalLaunches")
        
        if let crashData = plinksyDefaults.data(forKey: "PlinksyCrystalCrashReports"),
           let reports = try? JSONDecoder().decode([PlinksyCrystalCrashReport].self, from: crashData) {
            prismCrashReports = reports
        }
    }
    
    private func incrementCrystalLaunchCount() {
        totalCrystalLaunches += 1
        plinksyDefaults.set(totalCrystalLaunches, forKey: "PlinksyCrystalTotalLaunches")
    }
    
    func recordCrystalGameSession(duration: TimeInterval) {
        shardfallPlayTime += duration
        plinksyDefaults.set(shardfallPlayTime, forKey: "PlinksyCrystalGamePlayTime")
    }
    
    func recordCrystalCrash(error: Error, stackTrace: String = "") {
        let crashReport = PlinksyCrystalCrashReport(
            timestamp: Date(),
            errorDescription: error.localizedDescription,
            stackTrace: stackTrace,
            crystalDeviceInfo: PlinksyCrystalDeviceInfo()
        )
        
        prismCrashReports.append(crashReport)
        
        // Keep only last 12 crystal crash reports
        if prismCrashReports.count > 12 {
            prismCrashReports.removeFirst()
        }
        
        saveCrystalCrashReports()
    }
    
    private func saveCrystalCrashReports() {
        if let data = try? JSONEncoder().encode(prismCrashReports) {
            plinksyDefaults.set(data, forKey: "PlinksyCrystalCrashReports")
        }
    }
    
    static func getCrystalMemoryUsage() -> UInt64 {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size)/4
        
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        
        if kerr == KERN_SUCCESS {
            return info.resident_size
        } else {
            return 0
        }
    }
    
    func generateCrystalAnalyticsReport() -> String {
        return """
        Plinksy Shardfall Crystal Analytics Report
        ==========================================
        Total Crystal Launches: \(totalCrystalLaunches)
        Total Shardfall Play Time: \(String(format: "%.1f", shardfallPlayTime)) seconds
        Crystal Session Start: \(crystalSessionStartTime)
        Prism Crash Reports: \(prismCrashReports.count)
        Crystal Memory Usage: \(PlinksyCrystalAnalytics.getCrystalMemoryUsage() / 1024 / 1024) MB
        """
    }
}
