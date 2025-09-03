import Foundation
import AVFoundation
import UIKit

// MARK: - Crystal Audio Manager Implementation for Plinksy Shardfall

class PlinksyShardAudioManager: NSObject, ObservableObject {
    static let shared = PlinksyShardAudioManager()
    
    @Published var isCrystalMuted: Bool = false
    @Published var crystalVolume: Float = 1.0
    @Published var isCrystalAudioSessionActive: Bool = false
    
    private var crystalAudioEngine: AVAudioEngine?
    private var shardPlayerNode: AVAudioPlayerNode?
    private var crystalAudioFile: AVAudioFile?
    
    private let plinksyDefaults = UserDefaults.standard
    
    override init() {
        super.init()
        setupCrystalAudioSession()
        loadCrystalAudioSettings()
    }
    
    private func setupCrystalAudioSession() {
        do {
            let crystalAudioSession = AVAudioSession.sharedInstance()
            try crystalAudioSession.setCategory(.playback, mode: .default, options: [.allowBluetooth])
            try crystalAudioSession.setActive(true)
            isCrystalAudioSessionActive = true
            
            setupCrystalAudioEngine()
        } catch {
            print("Failed to setup crystal audio session: \(error)")
            isCrystalAudioSessionActive = false
        }
    }
    
    private func setupCrystalAudioEngine() {
        crystalAudioEngine = AVAudioEngine()
        shardPlayerNode = AVAudioPlayerNode()
        
        guard let engine = crystalAudioEngine, let player = shardPlayerNode else { return }
        
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: nil)
        
        do {
            try engine.start()
        } catch {
            print("Failed to start crystal audio engine: \(error)")
        }
    }
    
    private func loadCrystalAudioSettings() {
        isCrystalMuted = plinksyDefaults.bool(forKey: "PlinksyCrystalAudioMuted")
        crystalVolume = plinksyDefaults.float(forKey: "PlinksyCrystalAudioVolume")
        if crystalVolume == 0 { crystalVolume = 1.0 }
    }
    
    func saveCrystalAudioSettings() {
        plinksyDefaults.set(isCrystalMuted, forKey: "PlinksyCrystalAudioMuted")
        plinksyDefaults.set(crystalVolume, forKey: "PlinksyCrystalAudioVolume")
    }
    
    func playShardChime() {
        guard !isCrystalMuted, isCrystalAudioSessionActive else { return }
        
        // Generate synthetic crystal shard sound
        generateCrystalTone(frequency: 1200, duration: 0.4)
    }
    
    func playPrismAmbience() {
        guard !isCrystalMuted, isCrystalAudioSessionActive else { return }
        
        // Generate crystal ambience
        generatePrismAmbientTone(frequency: 300, duration: 2.5)
    }
    
    private func generateCrystalTone(frequency: Float, duration: Float) {
        guard let engine = crystalAudioEngine, let player = shardPlayerNode else { return }
        
        let sampleRate = Float(engine.mainMixerNode.outputFormat(forBus: 0).sampleRate)
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: engine.mainMixerNode.outputFormat(forBus: 0), frameCapacity: frameCount) else { return }
        
        buffer.frameLength = frameCount
        
        let channels = Int(buffer.format.channelCount)
        let frames = Int(buffer.frameLength)
        
        for channel in 0..<channels {
            let channelData = buffer.floatChannelData![channel]
            for frame in 0..<frames {
                let time = Float(frame) / sampleRate
                let amplitude = sin(2.0 * Float.pi * frequency * time) * crystalVolume * 0.4
                channelData[frame] = amplitude * exp(-time * 2.5) // Crystal decay envelope
            }
        }
        
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        if !player.isPlaying {
            player.play()
        }
    }
    
    private func generatePrismAmbientTone(frequency: Float, duration: Float) {
        guard let engine = crystalAudioEngine, let player = shardPlayerNode else { return }
        
        let sampleRate = Float(engine.mainMixerNode.outputFormat(forBus: 0).sampleRate)
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: engine.mainMixerNode.outputFormat(forBus: 0), frameCapacity: frameCount) else { return }
        
        buffer.frameLength = frameCount
        
        let channels = Int(buffer.format.channelCount)
        let frames = Int(buffer.frameLength)
        
        for channel in 0..<channels {
            let channelData = buffer.floatChannelData![channel]
            for frame in 0..<frames {
                let time = Float(frame) / sampleRate
                let amplitude = sin(2.0 * Float.pi * frequency * time) * crystalVolume * 0.15
                channelData[frame] = amplitude
            }
        }
        
        player.scheduleBuffer(buffer, at: nil, options: [.loops], completionHandler: nil)
        if !player.isPlaying {
            player.play()
        }
    }
    
    func stopAllCrystalSounds() {
        shardPlayerNode?.stop()
    }
    
    func setCrystalVolume(_ newVolume: Float) {
        crystalVolume = max(0.0, min(1.0, newVolume))
        crystalAudioEngine?.mainMixerNode.outputVolume = crystalVolume
        saveCrystalAudioSettings()
    }
    
    func toggleCrystalMute() {
        isCrystalMuted.toggle()
        crystalAudioEngine?.mainMixerNode.outputVolume = isCrystalMuted ? 0.0 : crystalVolume
        saveCrystalAudioSettings()
    }
}
