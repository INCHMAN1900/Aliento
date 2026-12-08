//
//  NotificationManager.swift
//  Aliento
//
//  Created by INCHMAN1900 on 2024/11/22.
//

import AppKit
import ApplicationServices

final class NotificationManager {
    static let shared = NotificationManager()

    private let notificationCenterBundleIdentifier = "com.apple.notificationcenterui"
    private let alertIdentifiers: Set<String> = [
        "AXNotificationCenterBannerStack",
        "AXNotificationCenterAlertStack",
        "AXNotificationCenterBanner",
        "AXNotificationCenterAlert",
        "AXSystemFloatingWindow",
    ]

    private lazy var clearAllLabels: Set<String> = Self.loadLocalizedLabels(for: ["Clear All"])
    private lazy var closeLabels: Set<String> = Self.loadLocalizedLabels(for: ["Close", "Clear"])

    private init() {}

    func clearAll() {
        Task {
            await clearNotifications()
            try? await Task.sleep(nanoseconds: 100_000_000)
            if !findNotificationElements().isEmpty {
                await clearNotifications()
            }
            playSuccessSoundIfNeeded()
        }
    }

    func acceptFaceTimeCall() async throws {
        let callNode = notificationCenterNodes().first { element in
            element.role == "AXGroup"
                && element.subrole == "AXSystemFloatingWindow"
                && element.description == "FACETIME_NOTIFICATION"
        }
        guard let callNode else { return }
        try await withHiddenCursor {
            try await self.handleFaceTimeCallNotification(callNode, accept: true)
        }
    }

    private func clearNotifications() async {
        let elements = findNotificationElements()
        for element in elements {
            if element.subrole == "AXSystemFloatingWindow",
                element.description == "FACETIME_NOTIFICATION"
            {
                try? await withHiddenCursor {
                    try await self.handleFaceTimeCallNotification(element, accept: false)
                }
                continue
            }

            if let action = findDismissAction(for: element) {
                element.performAction(action)
            }
        }
    }

    private func findDismissAction(for element: AXUIElement) -> String? {
        var fallbackCloseAction: String?

        for action in element.actionNames {
            let label = actionLabel(for: element, action: action)
            if clearAllLabels.contains(label) {
                return action
            }
            if fallbackCloseAction == nil, closeLabels.contains(label) {
                fallbackCloseAction = action
            }
        }

        return fallbackCloseAction
    }

    private func actionLabel(for element: AXUIElement, action: String) -> String {
        if let description = element.actionDescription(for: action), !description.isEmpty {
            return description
        }
        if action.hasPrefix("Name:") {
            let rest = action.dropFirst("Name:".count)
            if let newlineIndex = rest.firstIndex(of: "\n") {
                return String(rest[..<newlineIndex])
            }
            return String(rest)
        }
        return action
    }

    private func handleFaceTimeCallNotification(_ element: AXUIElement, accept: Bool) async throws {
        guard let callNodeFrame = element.frame else { return }
        let point = NSPoint(
            x: callNodeFrame.maxX - 45,
            y: accept ? callNodeFrame.minY + 35 : callNodeFrame.maxY - 35
        )
        try await simulateMouseClick(at: point)
    }

    private func withHiddenCursor(_ action: @escaping () async throws -> Void) async throws {
        let startMousePosition = NSEvent.mouseLocation.carbonPoint
        CGDisplayHideCursor(CGMainDisplayID())

        defer {
            DispatchQueue.main.async {
                CGEvent.invokeMouseAction(
                    at: startMousePosition,
                    eventType: .mouseMoved,
                    using: .left
                )
                CGDisplayShowCursor(CGMainDisplayID())
            }
        }

        try await action()
    }

    private func simulateMouseClick(at point: NSPoint) async throws {
        CGEvent.invokeMouseAction(at: point, eventType: .mouseMoved, using: .left)
        try await Task.sleep(nanoseconds: 100_000_000)
        CGEvent.invokeMouseAction(at: point, eventType: .leftMouseDown, using: .left)
        try await Task.sleep(nanoseconds: 50_000_000)
        CGEvent.invokeMouseAction(at: point, eventType: .leftMouseUp, using: .left)
    }

    private func playSuccessSoundIfNeeded() {
        guard findNotificationElements().isEmpty,
            UserDefaults.standard.bool(forKey: Keys.playSoundOnSuccess),
            let name = UserDefaults.standard.string(forKey: Keys.playSoundName),
            let sound = NSSound(named: NSSound.Name(name))
        else {
            return
        }
        sound.play()
    }

    private func notificationCenterNodes() -> [AXUIElement] {
        guard
            let application = NSWorkspace.shared.runningApplications.first(where: {
                $0.bundleIdentifier == notificationCenterBundleIdentifier
            })
        else {
            return []
        }

        let root = AXUIElementCreateApplication(application.processIdentifier)
        var currentChildren = root.children ?? []
        var allChildNodes: [AXUIElement] = []
        while !currentChildren.isEmpty {
            allChildNodes.append(contentsOf: currentChildren)
            currentChildren = currentChildren.compactMap(\.children).flatMap { $0 }
        }
        return allChildNodes
    }

    private func findNotificationElements() -> [AXUIElement] {
        notificationCenterNodes().filter { alertIdentifiers.contains($0.subrole) }
    }

    private static func loadLocalizedLabels(for keys: [String]) -> Set<String> {
        var labels = Set(keys)
        let bundlePath = "/System/Library/CoreServices/NotificationCenter.app"
        let loctableURL = URL(fileURLWithPath: "\(bundlePath)/Contents/Resources/Localizable.loctable")

        if let data = try? Data(contentsOf: loctableURL),
            let plist = try? PropertyListSerialization.propertyList(from: data, format: nil)
                as? [String: Any]
        {
            for value in plist.values {
                guard let table = value as? [String: Any] else { continue }
                for key in keys {
                    if let localized = table[key] as? String, !localized.isEmpty {
                        labels.insert(localized)
                    }
                }
            }
        }

        if let bundle = Bundle(path: bundlePath) {
            for key in keys {
                let localized = bundle.localizedString(forKey: key, value: nil, table: nil)
                if !localized.isEmpty {
                    labels.insert(localized)
                }
            }
        }

        return labels
    }
}
