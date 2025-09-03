import Foundation
import UIKit

// MARK: - Crystal Vibration Manager Implementation for Plinksy Shardfall

class PlinksyVibrationManager: ObservableObject {
    static let shared = PlinksyVibrationManager()
    
    @Published var isCrystalVibrationsEnabled: Bool = true
    
    private let crystalLightImpact = UIImpactFeedbackGenerator(style: .light)
    private let crystalMediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let crystalHeavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let shardSelectionFeedback = UISelectionFeedbackGenerator()
    private let prismNotificationFeedback = UINotificationFeedbackGenerator()
    
    private let plinksyDefaults = UserDefaults.standard
    
    private init() {
        loadCrystalVibrationSettings()
        prepareCrystalVibrations()
    }
    
    private func loadCrystalVibrationSettings() {
        isCrystalVibrationsEnabled = plinksyDefaults.bool(forKey: "PlinksyCrystalVibrationsEnabled")
        if plinksyDefaults.object(forKey: "PlinksyCrystalVibrationsEnabled") == nil {
            isCrystalVibrationsEnabled = true // Default to enabled
        }
    }
    
    private func prepareCrystalVibrations() {
        crystalLightImpact.prepare()
        crystalMediumImpact.prepare()
        crystalHeavyImpact.prepare()
        shardSelectionFeedback.prepare()
        prismNotificationFeedback.prepare()
    }
    
    func saveCrystalVibrationSettings() {
        plinksyDefaults.set(isCrystalVibrationsEnabled, forKey: "PlinksyCrystalVibrationsEnabled")
    }
    
    func toggleCrystalVibrations() {
        isCrystalVibrationsEnabled.toggle()
        saveCrystalVibrationSettings()
    }
    
    // MARK: - Crystal Vibration Feedback Methods
    
    func shardTap() {
        guard isCrystalVibrationsEnabled else { return }
        crystalLightImpact.impactOccurred()
    }
    
    func prismAction() {
        guard isCrystalVibrationsEnabled else { return }
        crystalMediumImpact.impactOccurred()
    }
    
    func shardfallEffect() {
        guard isCrystalVibrationsEnabled else { return }
        crystalHeavyImpact.impactOccurred()
    }
    
    func crystalMenuSelection() {
        guard isCrystalVibrationsEnabled else { return }
        shardSelectionFeedback.selectionChanged()
    }
    
    func crystalSuccess() {
        guard isCrystalVibrationsEnabled else { return }
        prismNotificationFeedback.notificationOccurred(.success)
    }
    
    func crystalWarning() {
        guard isCrystalVibrationsEnabled else { return }
        prismNotificationFeedback.notificationOccurred(.warning)
    }
    
    func crystalError() {
        guard isCrystalVibrationsEnabled else { return }
        prismNotificationFeedback.notificationOccurred(.error)
    }
    
    func plinksyCustomPattern() {
        guard isCrystalVibrationsEnabled else { return }
        
        DispatchQueue.main.async {
            self.crystalLightImpact.impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                self.crystalMediumImpact.impactOccurred()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    self.crystalLightImpact.impactOccurred()
                }
            }
        }
    }
}
