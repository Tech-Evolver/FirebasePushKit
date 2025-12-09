//
//  FirebasePushKit
//
//  Created by Tech-Evolver on 03/12/25.
//


import Foundation
import UserNotifications

public enum PushPermissionError: Error {
    case denied
    case unknown
}

public class PushPermissionManager {
    
    public init() {}
    
    /// Requests notification permissions (Alert, Badge, Sound)
    /// - Returns: Boolean indicating success
    public func requestAuthorization() async throws -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            throw error
        }
    }
    
    /// Checks the current authorization status
    public func getAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus
    }
}
