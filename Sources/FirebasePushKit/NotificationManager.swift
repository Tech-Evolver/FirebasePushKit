/**
 *
 *@copyright : ToXSL Technologies Pvt. Ltd. < www.toxsl.com >
 *@author     : Shiv Charan Panjeta < shiv@toxsl.com >
 *
 * All Rights Reserved.
 * Proprietary and confidential :  All information contained herein is, and remains
 * the property of ToXSL Technologies Pvt. Ltd. and its partners.
 * Unauthorized copying of this file, via any medium is strictly prohibited.
 */

import SwiftUI
import FirebaseMessaging
import UserNotifications

/// The payload received from a notification
@MainActor
public struct NotificationPayload: Identifiable, Equatable {
    public let id: String
    public let title: String?
    public let body: String?
    public let userInfo: [AnyHashable: Any]
    
    public init(userInfo: [AnyHashable: Any]) {
        self.id = UUID().uuidString
        self.userInfo = userInfo
        
        let aps = userInfo["aps"] as? [String: Any]
        let alert = aps?["alert"] as? [String: Any]
        
        self.title = alert?["title"] as? String ?? (userInfo["gcm.notification.title"] as? String)
        self.body = alert?["body"] as? String ?? (userInfo["gcm.notification.body"] as? String)
    }
    
    public static func == (lhs: NotificationPayload, rhs: NotificationPayload) -> Bool {
        return lhs.id == rhs.id
    }
}

@MainActor
public class NotificationManager: NSObject, ObservableObject {
    
    // MARK: - Published Properties
    @Published public var fcmToken: String?
    @Published public var lastIncomingNotification: NotificationPayload?
    @Published public var isRegistered: Bool = false
    
    // MARK: - Internal
    override public init() {
        super.init()
    }
    
    /// Configures the delegates. Must be called after FirebaseApp.configure()
    public func configure() {
        UNUserNotificationCenter.current().delegate = self
        Messaging.messaging().delegate = self
        checkCurrentToken()
    }
    
    // MARK: - Topic Management
    
    public func subscribe(to topic: String) async throws {
        try await Messaging.messaging().subscribe(toTopic: topic)
    }
    
    public func unsubscribe(from topic: String) async throws {
        try await Messaging.messaging().unsubscribe(fromTopic: topic)
    }
    
    // MARK: - Internal Helpers
    
    private func checkCurrentToken() {
        Messaging.messaging().token { token, error in
            if let token = token {
                self.fcmToken = token
                self.isRegistered = true
                print("[FirebasePushKit] Current FCM Token: \(token)")
            }
        }
    }
}

// MARK: - UNUserNotificationCenterDelegate (Foreground & Interaction)
extension NotificationManager: UNUserNotificationCenterDelegate {
    
    // 1. Called when notification arrives while app is in FOREGROUND
    public func userNotificationCenter(_ center: UNUserNotificationCenter,
                                     willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        let payload = NotificationPayload(userInfo: notification.request.content.userInfo)
        
        // Update observable state
        await MainActor.run {
            self.lastIncomingNotification = payload
        }
        
        // Show banner and sound even in foreground
        return [[.banner, .badge, .sound]]
    }
    
    // 2. Called when user TAPS a notification
    public func userNotificationCenter(_ center: UNUserNotificationCenter,
                                     didReceive response: UNNotificationResponse) async {
        let payload = NotificationPayload(userInfo: response.notification.request.content.userInfo)
        
        await MainActor.run {
            self.lastIncomingNotification = payload
        }
    }
}

// MARK: - MessagingDelegate (FCM Token Handling)
extension NotificationManager: MessagingDelegate {
    
    public func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let token = fcmToken else { return }
        
        print("[FirebasePushKit] FCM Token Refreshed: \(token)")
        
        Task { @MainActor in
            self.fcmToken = token
            self.isRegistered = true
        }
    }
}
