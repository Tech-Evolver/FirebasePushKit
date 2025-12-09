# FirebasePushKit

A lightweight, clean-architecture Swift Package for handling Firebase Remote Push Notifications in SwiftUI (iOS 15+).

## Features
- ✅ **SwiftUI Ready**: Observable state for UI updates.
- ✅ **Lifecycle Handling**: Handles Foreground, Background, and Terminated states.
- ✅ **Async/Await**: Modern Swift concurrency.
- ✅ **Topic Management**: Easy subscribe/unsubscribe methods.
- ✅ **FCM & APNs**: Automates token forwarding.

## Installation

### Swift Package Manager
1. In Xcode, go to **File > Add Packages...**
2. Enter the URL of this repository.
3. Select the `FirebasePushKit` library.

---

## Setup Guide

### 1. Prerequisites
1. Create a Firebase Project.
2. Download `GoogleService-Info.plist` and add it to your Xcode project.
3. **Important**: Go to Xcode Project > Targets > Signing & Capabilities.
   - Add **Push Notifications**.
   - Add **Background Modes** -> Check **Remote notifications**.
4. Upload your APNs Auth Key (.p8) to Firebase Console (Project Settings > Cloud Messaging).

### 2. Implementation in SwiftUI

We need an `AppDelegate` adapter to handle the raw APNs registration callbacks.

#### Step A: Configure App Entry Point

```swift
import SwiftUI
import FirebaseCore
import FirebasePushKit

class AppDelegate: NSObject, UIApplicationDelegate {
    
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
        // 1. Configure Firebase
        FirebaseApp.configure()
        
        // 2. Initialize FirebasePushKit
        FirebasePushKit.shared.initialize()
        
        return true
    }
    
    // 3. Handle APNs Token Registration
    func application(_ application: UIApplication, 
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        FirebasePushKit.shared.setAPNSToken(deviceToken)
    }
    
    func application(_ application: UIApplication, 
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Failed to register: \(error)")
    }
}

@main
struct MyApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // Inject the manager into the environment
    @StateObject var pushManager = FirebasePushKit.shared.notificationManager
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(pushManager)
                .task {
                    // Request Permission on launch
                    await FirebasePushKit.shared.requestPermissionAndRegister()
                }
        }
    }
}
