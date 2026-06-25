//
//  _x5_iosApp.swift
//  5x5-ios
//
//  Created by HK on 03/04/26.
//

import SwiftUI

@main
struct _x5_iosApp: App {
    init() {
        NotificationManager.shared.refreshNotifications(using: AppSettingsStore.shared.settings)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
