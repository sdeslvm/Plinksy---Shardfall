import Foundation

// MARK: - Crystal Permissions Manager for Plinksy Shardfall

class PlinksyCrystalPermissionsManager: NSObject, ObservableObject {
    
    override init() {
        super.init()
    }
    
    var allCrystalPermissionsGranted: Bool {
        return true
    }
    
    var hasRequiredCrystalPermissions: Bool {
        return true
    }
}
