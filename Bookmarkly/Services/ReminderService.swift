import Foundation
import UserNotifications

class ReminderService {
    static let shared = ReminderService()
    
    private init() {}
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification authorization error: \(error)")
            }
        }
    }
    
    func scheduleReminder(for bookmark: Bookmark) {
        guard let reminderDate = bookmark.reminderDate, reminderDate > Date() else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Bookmark Reminder"
        content.body = "Time to check: \(bookmark.title)"
        content.sound = .default
        content.userInfo = ["bookmarkID": bookmark.id.uuidString]
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(identifier: bookmark.id.uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    func cancelReminder(for bookmark: Bookmark) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [bookmark.id.uuidString])
    }
}
