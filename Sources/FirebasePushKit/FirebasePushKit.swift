import Foundation
import UIKit
import FirebaseMessaging

@MainActor
public final class FirebasePushKit {
    
    public static let shared = FirebasePushKit()
    
    // This is now safe because both classes are on the MainActor
    public let notificationManager: NotificationManager
    public let permissionManager: PushPermissionManager
    
    private init() {
        self.notificationManager = NotificationManager()
        self.permissionManager = PushPermissionManager()
    }
    
    // MARK: - Setup Methods
    
    public func initialize() {
        // Now safe to call sync
        notificationManager.configure()
    }
    
    public func setAPNSToken(_ deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
        print("[FirebasePushKit] APNs Token set")
    }
    
    // MARK: - Convenience Methods
    
    public func requestPermissionAndRegister() async {
        do {
            // permissionManager is not MainActor bound, so we await it
            let granted = try await permissionManager.requestAuthorization()
            if granted {
                // Registering needs to be on Main Thread (we are already here thanks to @MainActor class)
                UIApplication.shared.registerForRemoteNotifications()
            }
        } catch {
            print("[FirebasePushKit] Permission Error: \(error)")
        }
    }
}
