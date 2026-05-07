//
//  NotificationService.swift
//  IVAARO
//
//  Created by Evgeniy on 10.07.2025.
//






import UserNotifications
import UIKit

class NotificationService {
    static let shared = NotificationService()
    
    /// Запросить разрешение на уведомления
    func requestAuthorization() {
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]
        
        UNUserNotificationCenter.current().requestAuthorization(options: options) { granted, error in
            if granted {
                print("✅ Разрешение на уведомления получено")
            } else if let error = error {
                print("❌ Ошибка запроса разрешения: \(error)")
            } else {
                print("❌ Пользователь отказался от уведомлений")
            }
        }
    }
    
    /// Отправить уведомление о новом сообщении
    func sendMessageNotification(userName: String, messageCount: Int, chatID: String, otherUserID: String) {
        
        
        let content = UNMutableNotificationContent()
        content.title = "\(userName)"
        content.body = messageCount == 1 ?
            "Новое сообщение" :
            "\(messageCount) новых сообщений"
        content.sound = .default
        
        if #available(iOS 15.0, *) {
            content.interruptionLevel = .timeSensitive // Приоритетное уведомление
        }
        
        content.userInfo = [
            "chatID": chatID,
            "otherUserID": otherUserID,
            "notificationType": "new_message"
        ]
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "msg_\(chatID)_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Ошибка отправки уведомления: \(error)")
            }
        }
    }
    
    /// Очистить все уведомления
    func clearAllNotifications() {
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("🧹 Все уведомления очищены")
    }
    
    /// Очистить бейдж
    func clearBadge() {
        UIApplication.shared.applicationIconBadgeNumber = 0
    }
    
    /// Проверить настройки уведомлений
    func checkNotificationSettings() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            print("📱 Настройки уведомлений:")
            print("   - Разрешены: \(settings.authorizationStatus == .authorized)")
            print("   - Статус: \(settings.authorizationStatus.rawValue)")
            print("   - Баннеры: \(settings.alertSetting == .enabled)")
            print("   - Звук: \(settings.soundSetting == .enabled)")
            print("   - Бейдж: \(settings.badgeSetting == .enabled)")
        }
    }
}

