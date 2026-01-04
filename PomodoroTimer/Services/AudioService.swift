import AVFoundation
import AudioToolbox

protocol AudioServiceProtocol {
    func playSound(type: SoundType)
    func stopSound()
    func configureAudioSession()
}

class AudioService: AudioServiceProtocol {
    private var audioPlayer: AVAudioPlayer?
    
    init() {
        configureAudioSession()
    }
    
    func playSound(type: SoundType) {
        if let soundURL = Bundle.main.url(forResource: type.rawValue, withExtension: "mp3") {
            do {
                audioPlayer = try AVAudioPlayer(contentsOf: soundURL)
                audioPlayer?.play()
            } catch {
                print("Audio playback error: \(error)")
                playSystemSoundFallback()
            }
        } else {
            print("Sound file not found: \(type.rawValue), using system sound")
            playSystemSoundFallback()
        }
    }
    
    private func playSystemSoundFallback() {
        // ID 1005 is the standard alarm sound
        AudioServicesPlaySystemSound(1005)
    }
    
    func stopSound() {
        audioPlayer?.stop()
    }
    
    func configureAudioSession() {
        do {
            // 设置为 playback 模式，并允许与其他音频混音 (mixWithOthers)
            // 这样可以在用户听歌时播放番茄钟音效或白噪音，而不会打断音乐
            try AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers, .duckOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            AppLogger.core.info("Audio session configured with mixWithOthers")
        } catch {
            AppLogger.core.error("Audio session configuration error: \(error.localizedDescription)")
        }
    }
}
