import CoreHaptics
import UIKit

protocol HapticServiceProtocol {
    func playImpact()
    func playNotification(type: UINotificationFeedbackGenerator.FeedbackType)
}

class HapticService: HapticServiceProtocol {
    func playImpact() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    func playNotification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
}
