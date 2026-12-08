//
//  AXUIElement+Extensions.swift
//  Aliento
//
//  Created by INCHMAN1900 on 2024/11/21.
//

import Cocoa

extension AXUIElement {
    var size: CGSize? {
        if let value = copyAttribute(.size) {
            var size = CGSize.zero
            if AXValueGetValue(value as! AXValue, .cgSize, &size) {
                return size
            }
        }
        return nil
    }

    var position: CGPoint? {
        if let value = copyAttribute(.position) {
            var position = CGPoint.zero
            if AXValueGetValue(value as! AXValue, .cgPoint, &position) {
                return position
            }
        }
        return nil
    }

    var frame: NSRect? {
        if let size, let position {
            return NSRect(origin: position, size: size)
        }
        return nil
    }

    var role: String {
        copyAttribute(.role) as? String ?? ""
    }

    var subrole: String {
        copyAttribute(.subrole) as? String ?? ""
    }

    var description: String {
        copyAttribute(.description) as? String ?? ""
    }

    var children: [AXUIElement]? {
        copyAttribute(.children) as? [AXUIElement]
    }

    var actionNames: [String] {
        var names: CFArray?
        guard AXUIElementCopyActionNames(self, &names) == .success,
            let actions = names as? [String]
        else {
            return []
        }
        return actions
    }

    func actionDescription(for action: String) -> String? {
        var description: CFString?
        guard AXUIElementCopyActionDescription(self, action as CFString, &description) == .success
        else {
            return nil
        }
        return description as String?
    }

    @discardableResult
    func performAction(_ action: String) -> Bool {
        AXUIElementPerformAction(self, action as CFString) == .success
    }

    func copyAttribute(_ name: AttributeName) -> CFTypeRef? {
        var value: CFTypeRef?
        if AXUIElementCopyAttributeValue(self, name.attribute as CFString, &value) == .success {
            return value
        }
        return nil
    }
}

enum AttributeName {
    case role
    case subrole
    case description
    case children
    case position
    case size

    var attribute: String {
        switch self {
        case .role: return kAXRoleAttribute
        case .subrole: return kAXSubroleAttribute
        case .description: return kAXDescriptionAttribute
        case .children: return kAXChildrenAttribute
        case .position: return kAXPositionAttribute
        case .size: return kAXSizeAttribute
        }
    }
}
