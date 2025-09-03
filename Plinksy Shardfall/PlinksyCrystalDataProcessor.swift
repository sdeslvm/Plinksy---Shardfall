import Foundation
import Combine

// MARK: - Crystal Data Processor for Plinksy Shardfall

class PlinksyCrystalDataProcessor: ObservableObject {
    @Published var crystalProcessingState: CrystalProcessingState = .crystalIdle
    @Published var crystalDataCache: [String: Any] = [:]
    
    private var crystalProcessingQueue = DispatchQueue(label: "plinksy.crystal.processing", qos: .userInitiated)
    private var crystalCancellables = Set<AnyCancellable>()
    
    enum CrystalProcessingState {
        case crystalIdle
        case crystalProcessing
        case crystalCompleted
        case crystalFailed(Error)
    }
    
    func processCrystalGameData(_ rawData: Data) -> AnyPublisher<[String: Any], Error> {
        return Future { [weak self] promise in
            self?.crystalProcessingQueue.async {
                do {
                    let processedData = try self?.parseCrystalData(rawData) ?? [:]
                    DispatchQueue.main.async {
                        self?.crystalDataCache.merge(processedData) { _, new in new }
                        self?.crystalProcessingState = .crystalCompleted
                        promise(.success(processedData))
                    }
                } catch {
                    DispatchQueue.main.async {
                        self?.crystalProcessingState = .crystalFailed(error)
                        promise(.failure(error))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    private func parseCrystalData(_ data: Data) throws -> [String: Any] {
        guard let jsonObject = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw PlinksyCrystalDataError.invalidCrystalFormat
        }
        
        var processedCrystalData: [String: Any] = [:]
        
        // Process crystal game configuration
        if let gameConfig = jsonObject["gameConfig"] as? [String: Any] {
            processedCrystalData["plinksyCrystalConfig"] = transformCrystalGameConfig(gameConfig)
        }
        
        // Process crystal user data
        if let userData = jsonObject["userData"] as? [String: Any] {
            processedCrystalData["plinksyCrystalUserData"] = sanitizeCrystalUserData(userData)
        }
        
        // Process crystal settings
        if let settings = jsonObject["settings"] as? [String: Any] {
            processedCrystalData["plinksyCrystalSettings"] = optimizeCrystalSettings(settings)
        }
        
        return processedCrystalData
    }
    
    private func transformCrystalGameConfig(_ config: [String: Any]) -> [String: Any] {
        var transformed: [String: Any] = [:]
        
        for (key, value) in config {
            let newKey = "plinksycrystal_" + key.lowercased()
            transformed[newKey] = value
        }
        
        return transformed
    }
    
    private func sanitizeCrystalUserData(_ userData: [String: Any]) -> [String: Any] {
        var sanitized: [String: Any] = [:]
        
        let allowedCrystalKeys = ["score", "level", "achievements", "preferences", "crystals", "shards"]
        
        for key in allowedCrystalKeys {
            if let value = userData[key] {
                sanitized["crystaluser_" + key] = value
            }
        }
        
        return sanitized
    }
    
    private func optimizeCrystalSettings(_ settings: [String: Any]) -> [String: Any] {
        var optimized: [String: Any] = [:]
        
        for (key, value) in settings {
            if let stringValue = value as? String {
                optimized[key] = PlinksyCrystalSecurityLayer.shared.encryptCrystalData(stringValue)
            } else {
                optimized[key] = value
            }
        }
        
        return optimized
    }
    
    func clearCrystalCache() {
        crystalDataCache.removeAll()
        crystalProcessingState = .crystalIdle
    }
    
    func getCachedCrystalData(for key: String) -> Any? {
        return crystalDataCache[key]
    }
}

// MARK: - Crystal Error Handling Implementation

enum PlinksyCrystalDataError: Error, LocalizedError {
    case invalidCrystalFormat
    case crystalProcessingFailed
    case crystalCacheMiss
    
    var errorDescription: String? {
        switch self {
        case .invalidCrystalFormat:
            return "Invalid crystal data format for Plinksy Shardfall"
        case .crystalProcessingFailed:
            return "Crystal data processing failed for Plinksy Shardfall"
        case .crystalCacheMiss:
            return "Crystal data not found in Plinksy cache"
        }
    }
}
