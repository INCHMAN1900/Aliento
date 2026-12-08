//
//  AlientoAppDelegate.swift
//  Aliento
//
//  Created by INCHMAN1900 on 2024/11/22.
//

import KeyboardShortcuts
import SwiftUI

extension KeyboardShortcuts.Name {
    static let clearNotifications = Self(
        "clearNotifications",
        initial: .init(.escape, modifiers: [.command])
    )
    static let faceTimeCall = Self("FaceTimeCall")
}

final class AlientoAppDelegate: NSObject, NSApplicationDelegate {
    static var instance: AlientoAppDelegate?

    func applicationDidFinishLaunching(_ notification: Notification) {
        AlientoAppDelegate.instance = self

        #if DEBUG
        UserDefaults.standard.set(false, forKey: Keys.appHasBeenOpened)
        #endif
        let appHasBeenOpened = UserDefaults.standard.bool(forKey: Keys.appHasBeenOpened)
        if !appHasBeenOpened {
            UserDefaults.standard.setValue(true, forKey: Keys.appHasBeenOpened)
            openSettings()
        }

        KeyboardShortcuts.onKeyDown(for: .clearNotifications) {
            if self.checkAccessibility() {
                NotificationManager.shared.clearAll()
            }
        }
        KeyboardShortcuts.onKeyDown(for: .faceTimeCall) {
            Task {
                try? await NotificationManager.shared.acceptFaceTimeCall()
            }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        openSettings()
        return true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        NSApplication.shared.setActivationPolicy(.accessory)
        return false
    }

    func openSettings() {
        NSApplication.shared.setActivationPolicy(.regular)
        CGEvent.invokeKeyboardAction(keyCode: 0x2B, keyDown: true, flags: .maskCommand)
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            NSApp.keyWindow?.makeFirstResponder(nil)
        }
    }

    func checkAccessibility(withPrompt: Bool = false) -> Bool {
        if withPrompt {
            let options = [
                kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true
            ]
            return AXIsProcessTrustedWithOptions(options as CFDictionary)
        }
        return AXIsProcessTrusted()
    }

    func openAccessibilitySettings() {
        _ = checkAccessibility(withPrompt: true)
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }
}
