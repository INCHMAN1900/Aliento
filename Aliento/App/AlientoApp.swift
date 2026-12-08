//
//  AlientoApp.swift
//  Aliento
//
//  Created by INCHMAN1900 on 2024/11/22.
//

import Sparkle
import SwiftUI

let updaterController = SPUStandardUpdaterController(
    startingUpdater: true,
    updaterDelegate: nil,
    userDriverDelegate: nil
)

@main
struct AlientoApp: App {
    @NSApplicationDelegateAdaptor(AlientoAppDelegate.self) var delegate: AlientoAppDelegate

    @AppStorage(Keys.showMenubarIcon) var showMenubarIcon = false

    var body: some Scene {
        Settings {
            SettingView()
        }

        MenuBarExtra(
            isInserted: $showMenubarIcon,
            content: {
                Button("Clear Notifications") {
                    NotificationManager.shared.clearAll()
                }
                Divider()
                Button("Settings") {
                    AlientoAppDelegate.instance?.openSettings()
                }
                .keyboardShortcut(",")
                CheckForUpdatesView(updater: updaterController.updater)
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .keyboardShortcut("q")
            },
            label: {
                Image(systemName: "wind")
            }
        )
    }
}
