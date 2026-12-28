import Foundation

/// Đoạn cần ghi đè để thay `backspaceCount` ký tự ngay trước con trỏ, gồm cả phần gợi ý
/// tự điền đang được bôi đen sau con trỏ. Đơn vị UTF-16, khớp với Accessibility API.
/// Trả về nil khi vị trí con trỏ không đủ tin cậy để ghi đè.
public func textReplacementRange(backspaceCount: Int, caret: Int, selectionLength: Int) -> NSRange? {
    guard backspaceCount >= 0, selectionLength >= 0, caret >= backspaceCount else { return nil }
    return NSRange(location: caret - backspaceCount, length: backspaceCount + selectionLength)
}
