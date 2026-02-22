import Foundation
import UserNotifications

class NotificationManager {
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }

    /// ドライブ完了通知を送信
    func sendDriveCompletionNotification(
        tollCost: Double,
        gasCost: Double,
        totalCost: Double,
        recordId: UUID
    ) {
        let content = UNMutableNotificationContent()
        content.title = "ドライブ完了"

        let tollText = formatCurrency(tollCost)
        let gasText = formatCurrency(gasCost)
        let totalText = formatCurrency(totalCost)

        if tollCost > 0 {
            content.body = "高速料金 \(tollText) + ガソリン代 \(gasText) = 合計 \(totalText)"
        } else {
            content.body = "ガソリン代 \(gasText)（一般道のみ）"
        }

        content.sound = .default
        content.userInfo = ["recordId": recordId.uuidString]

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "driveComplete_\(recordId.uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to send notification: \(error)")
            }
        }
    }

    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: NSNumber(value: amount)) ?? "¥\(Int(amount))"
    }
}
