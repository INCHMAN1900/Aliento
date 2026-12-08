//
//  WelcomeView.swift
//  Aliento
//
//  Created by INCHMAN1900 on 2024/11/22.
//

import KeyboardShortcuts
import SwiftUI
import UserNotifications

struct WelcomeView: View {
    @Binding var permissionGranted: Bool
    var onClose: () -> Void

    @State private var page = 0
    @State private var testNotificationSent = false

    var body: some View {
        VStack {
            Image("Icon")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
            if page == 0 {
                centeredText("Welcome to Aliento")
                    .font(.system(size: 20))
                    .fontWeight(.semibold)
                    .padding(.bottom, 12)
                centeredText(
                    "A simple application to help you clear notifications without moving your mouse."
                )
                Spacer()
                Button("Start") {
                    page += 1
                }
                .keyboardShortcut(.return, modifiers: [])
            }
            if page == 1 {
                centeredText(
                    "First, Aliento uses the Accessibility API to find notifications on screen."
                )
                .padding(.top, 24)
                Spacer()
                if permissionGranted {
                    Text("Permission Granted")
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                    Button("Next") {
                        page += 1
                    }
                    .keyboardShortcut(.return, modifiers: [])
                } else {
                    Button("Grant Accessibility Permission") {
                        AlientoAppDelegate.instance?.openAccessibilitySettings()
                    }
                }
            }
            if page == 2 {
                centeredText("Set the shortcut for clearing notifications:")
                    .padding(.top, 24)
                KeyboardShortcuts.Recorder(for: .clearNotifications)
                    .padding(.top, 4)
                    .padding(.bottom, 8)
                centeredText("By default, Aliento uses Command + Escape.")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Next") {
                    page += 1
                }
                .keyboardShortcut(.return, modifiers: [])
            }
            if page == 3 {
                centeredText("You're all set 🎉🎉.")
                    .padding(.top, 24)
                Spacer()
                if testNotificationSent, let shortcut = KeyboardShortcuts.Name.clearNotifications.shortcut {
                    centeredText("Now press \(shortcut) to clear the notifications.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                Button("Send Test Notification") {
                    sendTestNotification()
                }
                Button("Close") {
                    onClose()
                }
            }
        }
        .padding(16)
        .frame(width: 300, height: 300)
    }

    func sendTestNotification() {
        testNotificationSent = true
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert]) { _, _ in
            let content = UNMutableNotificationContent()
            content.title = "Notification from Aliento"
            content.subtitle = "Press keyboard shortcut to dismiss"
            let request = UNNotificationRequest(
                identifier: UUID().uuidString,
                content: content,
                trigger: nil
            )
            UNUserNotificationCenter.current().add(request)
        }
    }

    @ViewBuilder
    func centeredText(_ text: String) -> some View {
        Text(text)
            .lineSpacing(1)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }
}

#Preview {
    WelcomeView(permissionGranted: .constant(false), onClose: {})
}
