import ApplicationServices
import EverkeyEngine

/// Thay chữ trực tiếp trong ô đang focus, không giả lập phím xoá.
/// Dành cho ô nuốt mất phím xoá giả lập (Spotlight). Cách làm tham khảo XKey (MIT).
enum AccessibilityTextReplacer {
    // Chạy ngay trong event tap callback → app treo thì phải bỏ cuộc nhanh
    private static let messagingTimeout: Float = 0.1

    /// Trả về false nếu ô không cho thay — khi đó con trỏ được trả về chỗ cũ.
    static func replaceBeforeCaret(count: Int, with text: String) -> Bool {
        guard let field = AXUIElement.focused else { return false }
        AXUIElementSetMessagingTimeout(field, messagingTimeout)

        guard let selection = field.selectedRange,
              let target = textReplacementRange(
                backspaceCount: count, caret: selection.location, selectionLength: selection.length),
              field.select(CFRange(location: target.location, length: target.length))
        else { return false }

        if field.replaceSelection(with: text) { return true }
        _ = field.select(selection)
        return false
    }
}

extension AXUIElement {
    static var focused: AXUIElement? {
        AXUIElementCreateSystemWide().value(of: kAXFocusedUIElementAttribute).map { $0 as! AXUIElement }
    }

    func string(of attribute: String) -> String? {
        value(of: attribute) as? String
    }

    fileprivate var selectedRange: CFRange? {
        guard let value = value(of: kAXSelectedTextRangeAttribute), CFGetTypeID(value) == AXValueGetTypeID() else { return nil }
        var range = CFRange()
        return AXValueGetValue(value as! AXValue, .cfRange, &range) ? range : nil
    }

    fileprivate func select(_ range: CFRange) -> Bool {
        var range = range
        guard let value = AXValueCreate(.cfRange, &range) else { return false }
        return AXUIElementSetAttributeValue(self, kAXSelectedTextRangeAttribute as CFString, value) == .success
    }

    fileprivate func replaceSelection(with text: String) -> Bool {
        AXUIElementSetAttributeValue(self, kAXSelectedTextAttribute as CFString, text as CFString) == .success
    }

    private func value(of attribute: String) -> CFTypeRef? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(self, attribute as CFString, &value) == .success else { return nil }
        return value
    }
}
