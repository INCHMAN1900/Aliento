//
//  CGEvent+Extensions.swift
//  Aliento
//
//  Created by INCHMAN1900 on 2024/11/22.
//

import AppKit

extension CGEvent {
    static func invokeMouseAction(
        at point: NSPoint,
        eventType: CGEventType,
        using button: CGMouseButton
    ) {
        CGEvent(
            mouseEventSource: nil,
            mouseType: eventType,
            mouseCursorPosition: point,
            mouseButton: button
        )?.post(tap: .cghidEventTap)
    }

    static func invokeKeyboardAction(keyCode: UInt16, keyDown: Bool, flags: CGEventFlags) {
        let eventSource = CGEventSource(stateID: .hidSystemState)
        guard
            let keyCommand = CGEvent(
                keyboardEventSource: eventSource,
                virtualKey: keyCode,
                keyDown: keyDown
            )
        else {
            return
        }
        keyCommand.flags = flags
        if let event = NSEvent(cgEvent: keyCommand) {
            NSApp.sendEvent(event)
        }
    }
}

extension NSPoint {
    var carbonPoint: CGPoint {
        guard let screen = NSScreen.main else { return self }
        return CGPoint(x: x, y: screen.frame.size.height - y)
    }
}
