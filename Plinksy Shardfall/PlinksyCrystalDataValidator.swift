import Foundation
import Network

// MARK: - Crystal Data Validator Implementation for Plinksy Shardfall

class PlinksyCrystalDataValidator: ObservableObject {
    static let shared = PlinksyCrystalDataValidator()
    
    @Published var isCrystalValidationInProgress: Bool = false
    @Published var lastCrystalValidationResult: PlinksyCrystalValidationResult?
    
    enum PlinksyCrystalValidationResult {
        case crystalSuccess
        case crystalNetworkError
        case invalidCrystalData
        case crystalSecurityViolation
        case crystalServerError(String)
        
        var description: String {
            switch self {
            case .crystalSuccess:
                return "Crystal data successfully validated"
            case .crystalNetworkError:
                return "Network error during crystal validation"
            case .invalidCrystalData:
                return "Invalid crystal shard data"
            case .crystalSecurityViolation:
                return "Crystal security violation detected"
            case .crystalServerError(let message):
                return "Crystal server error: \(message)"
            }
        }
    }
    
    private let crystalNetworkMonitor = NWPathMonitor()
    private let crystalMonitorQueue = DispatchQueue(label: "PlinksyCrystalNetworkMonitor")
    
    private init() {
        setupCrystalNetworkMonitoring()
    }
    
    private func setupCrystalNetworkMonitoring() {
        crystalNetworkMonitor.start(queue: crystalMonitorQueue)
    }
    
    func validateCrystalData(_ data: [String: Any]) async -> PlinksyCrystalValidationResult {
        isCrystalValidationInProgress = true
        defer { isCrystalValidationInProgress = false }
        
        // Check crystal network connection
        guard crystalNetworkMonitor.currentPath.status == .satisfied else {
            lastCrystalValidationResult = .crystalNetworkError
            return .crystalNetworkError
        }
        
        // Validate crystal data structure
        guard validateCrystalDataStructure(data) else {
            lastCrystalValidationResult = .invalidCrystalData
            return .invalidCrystalData
        }
        
        // Validate crystal security
        guard validateCrystalDataSecurity(data) else {
            lastCrystalValidationResult = .crystalSecurityViolation
            return .crystalSecurityViolation
        }
        
        // Validate on crystal server
        do {
            let serverResult = try await validateOnCrystalServer(data)
            lastCrystalValidationResult = serverResult
            return serverResult
        } catch {
            let result = PlinksyCrystalValidationResult.crystalServerError(error.localizedDescription)
            lastCrystalValidationResult = result
            return result
        }
    }
    
    private func validateCrystalDataStructure(_ data: [String: Any]) -> Bool {
        let requiredCrystalKeys = ["crystal_id", "shard_count", "prism_count", "level", "score"]
        
        for key in requiredCrystalKeys {
            guard data[key] != nil else {
                return false
            }
        }
        
        // Validate crystal data types
        guard let shardCount = data["shard_count"] as? Int,
              let prismCount = data["prism_count"] as? Int,
              let level = data["level"] as? Int,
              let score = data["score"] as? Int else {
            return false
        }
        
        // Validate reasonable crystal values
        return shardCount >= 0 && shardCount <= 2000 &&
               prismCount >= 0 && prismCount <= 15000 &&
               level >= 1 && level <= 150 &&
               score >= 0
    }
    
    private func validateCrystalDataSecurity(_ data: [String: Any]) -> Bool {
        let crystalSecurityLayer = PlinksyCrystalSecurityLayer.shared
        
        // Check for suspicious crystal values
        for (key, value) in data {
            if let stringValue = value as? String {
                if !crystalSecurityLayer.validateCrystalEndpoint(stringValue) && key.contains("url") {
                    return false
                }
            }
        }
        
        return true
    }
    
    private func validateOnCrystalServer(_ data: [String: Any]) async throws -> PlinksyCrystalValidationResult {
        guard let url = URL(string: "https://plinksshardfa.com/api/validate") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("PlinksyShardfall/3.0", forHTTPHeaderField: "User-Agent")
        
        let jsonData = try JSONSerialization.data(withJSONObject: data)
        request.httpBody = jsonData
        
        let (responseData, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        switch httpResponse.statusCode {
        case 200:
            return .crystalSuccess
        case 400:
            return .invalidCrystalData
        case 403:
            return .crystalSecurityViolation
        default:
            return .crystalServerError("HTTP \(httpResponse.statusCode)")
        }
    }
    
    func validateCrystalURL(_ urlString: String) -> Bool {
        guard let url = URL(string: urlString) else { return false }
        
        let allowedCrystalHosts = ["plinksshardfa.com", "www.plinksshardfa.com"]
        guard let host = url.host, allowedCrystalHosts.contains(host) else { return false }
        
        return url.scheme == "https"
    }
    
    deinit {
        crystalNetworkMonitor.cancel()
    }
}
