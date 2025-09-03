import Foundation

// MARK: - Crystal Web Status Extensions for Plinksy Shardfall

/// Protocol for crystal web status comparison
protocol CrystalWebStatusComparable {
    func isCrystalEquivalent(to other: Self) -> Bool
}

// MARK: - Crystal Web Status Enumeration

/// Crystal web status enumeration for Plinksy Shardfall
enum PlinksyShardWebStatus: Equatable, CrystalWebStatusComparable {
    case crystalStandby
    case crystalProgressing(progress: Double)
    case crystalFinished
    case crystalFailure(reason: String)
    case crystalNoConnection

    // MARK: - Crystal Status Comparison

    func isCrystalEquivalent(to other: PlinksyShardWebStatus) -> Bool {
        switch (self, other) {
        case (.crystalStandby, .crystalStandby),
            (.crystalFinished, .crystalFinished),
            (.crystalNoConnection, .crystalNoConnection):
            return true
        case let (.crystalProgressing(a), .crystalProgressing(b)):
            return abs(a - b) < 0.0001
        case let (.crystalFailure(reasonA), .crystalFailure(reasonB)):
            return reasonA == reasonB
        default:
            return false
        }
    }

    // MARK: - Crystal Status Properties

    var crystalProgress: Double? {
        guard case let .crystalProgressing(value) = self else { return nil }
        return value
    }

    var isCrystalSuccessful: Bool {
        switch self {
        case .crystalFinished: return true
        default: return false
        }
    }

    var hasCrystalError: Bool {
        switch self {
        case .crystalFailure, .crystalNoConnection: return true
        default: return false
        }
    }
}

// MARK: - Crystal Status Extensions

extension PlinksyShardWebStatus {
    var crystalErrorReason: String? {
        guard case let .crystalFailure(reason) = self else { return nil }
        return reason
    }
    
    /// Debug description of crystal status
    var crystalDebugDescription: String {
        switch self {
        case .crystalStandby:
            return "Crystal Standby"
        case .crystalProgressing(let progress):
            return "Crystal Loading \(Int(progress * 100))%"
        case .crystalFinished:
            return "Crystal Completed"
        case .crystalFailure(let reason):
            return "Crystal Error: \(reason)"
        case .crystalNoConnection:
            return "Crystal No Connection"
        }
    }
}

// MARK: - Custom Crystal Equatable Implementation

extension PlinksyShardWebStatus {
    static func == (lhs: PlinksyShardWebStatus, rhs: PlinksyShardWebStatus) -> Bool {
        lhs.isCrystalEquivalent(to: rhs)
    }
}
