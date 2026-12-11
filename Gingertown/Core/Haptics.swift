import UIKit
import UserNotifications

enum Haptics {
    static var enabled = true

    static func tap() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func thud() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func error() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}

enum Notifier {
    private static let dailyID = "gingertown.daily"
    private static let batchID = "gingertown.batch"

    static func requestPermission(_ completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    static func scheduleDaily(hour: Int, minute: Int) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [dailyID])
        let content = UNMutableNotificationContent()
        content.title = "Gingertown misses you"
        content.body = "Bake a focus batch, rescue a melting lollipop, or log today's spending."
        content.sound = .default
        var c = DateComponents()
        c.hour = hour
        c.minute = minute
        center.add(UNNotificationRequest(identifier: dailyID, content: content,
                                         trigger: UNCalendarNotificationTrigger(dateMatching: c, repeats: true)))
    }

    static func cancelDaily() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [dailyID])
    }

    static func scheduleBatchDone(after seconds: TimeInterval) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [batchID])
        guard seconds > 1 else { return }
        let content = UNMutableNotificationContent()
        content.title = "Your batch is ready!"
        content.body = "Fresh cookies from the focus factory. Come collect your crumbs."
        content.sound = .default
        center.add(UNNotificationRequest(identifier: batchID, content: content,
                                         trigger: UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)))
    }

    static func cancelBatch() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [batchID])
    }
}
