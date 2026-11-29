//
//  FinanceFlowApp.swift
//  FinanceFlow
//
//  Created by HAVVA on 4.03.2026.
//

import SwiftUI
import Firebase
import UserNotifications

@main
struct FinanceFlowApp: App {
    private let dependencies: AppDependencies

    init() {
        if Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil {
            FirebaseApp.configure()
        }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--uitesting") {
            dependencies = AppDependencies.uiTesting()
        } else {
            dependencies = AppDependencies.live()
        }
        #else
        dependencies = AppDependencies.live()
        #endif
    }
    var body: some Scene {
        WindowGroup {
            ContentView(dependencies: dependencies)
        }
    }
}
