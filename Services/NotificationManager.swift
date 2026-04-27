import Foundation
import UserNotifications

class NotificationManager {
    
    static let shared = NotificationManager()
    private init() {}
    
    // MARK: - Request Permission ✅
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) { granted, error in
            
            if granted {
                print("✅ Notifications enabled")
            } else {
                print("❌ Notifications denied")
            }
        }
    }
    
    // MARK: - Task Reminder 📅
    
    func scheduleTaskNotification(title: String, time: Date) {
        
        let content = UNMutableNotificationContent()
        content.title = "Health Task Reminder 💊"
        content.body = title
        content.sound = .default
        
        // ⏰ 5 minutes BEFORE task
        guard let reminderTime = Calendar.current.date(
            byAdding: .minute,
            value: -5,
            to: time
        ) else { return }
        
        let triggerDate = Calendar.current.dateComponents(
            [.hour, .minute],
            from: reminderTime
        )
        
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: triggerDate,
            repeats: true   // daily recurring
        )
        
        let identifier = "TASK-\(UUID().uuidString)"
        
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
        
        print("🔔 Task notification scheduled for \(title)")
    }
    
    // MARK: - Medicine Reminder 💊
    
    func scheduleMedicineReminder(
        medicineName: String,
        time: Date
    ) {
        
        let content = UNMutableNotificationContent()
        content.title = "Medicine Reminder 💊"
        content.body = "Time to take \(medicineName)"
        content.sound = .default
        
        let triggerDate = Calendar.current.dateComponents(
            [.hour, .minute],
            from: time
        )
        
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: triggerDate,
            repeats: true   // daily recurring
        )
        
        let identifier = "MED-\(UUID().uuidString)"
        
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
        
        print("💊 Medicine reminder set for \(medicineName)")
    }
    
    // MARK: - Optional: Cancel All (Demo Safety)
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("🗑 All notifications cleared")
    }
}
