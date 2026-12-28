import AppKit

enum InjectionMode {
    case fast
    case slowTerminal   // Terminal: 8ms BS, 25ms wait, 8ms text, one-by-one
    case slowIDE        // JetBrains: 12ms BS, 30ms wait, 12ms text, one-by-one
    case addressBar     // Browser address bars: U+202F workaround
    case spotlight      // Spotlight: thay chữ qua Accessibility; delay chỉ dùng khi cách đó thất bại

    var delays: (backspace: UInt32, wait: UInt32, text: UInt32) {
        switch self {
        case .fast, .addressBar: return (0, 0, 0)
        case .spotlight:         return (1_000, 3_000, 1_000)
        case .slowTerminal:      return (8_000, 25_000, 8_000)
        case .slowIDE:           return (12_000, 30_000, 12_000)
        }
    }

    var usesOneByOne: Bool {
        switch self {
        case .slowTerminal, .slowIDE: return true
        default: return false
        }
    }
}

class AppBehaviorDetector {
    static let shared = AppBehaviorDetector()
    private init() {}

    private var currentBundleID: String?

    private static let terminalBundleIDs: Set<String> = [
        "com.apple.Terminal", "io.alacritty", "com.mitchellh.ghostty",
        "net.kovidgoyal.kitty", "com.github.wez.wezterm", "com.raphaelamorim.rio",
        "com.googlecode.iterm2", "dev.warp.Warp-Stable", "co.zeit.hyper",
        "org.tabby", "com.termius-dmg.mac", "com.cmuxterm.app",
    ]

    func updateApp(bundleID: String?) {
        currentBundleID = bundleID
    }

    func detectMode() -> InjectionMode {
        if let mode = modeForFocusedField() { return mode }
        guard let bundleID = currentBundleID else { return .fast }
        if Self.terminalBundleIDs.contains(bundleID) { return .slowTerminal }
        if bundleID.hasPrefix("com.jetbrains") { return .slowIDE }
        return .fast
    }

    // MARK: - Focused Field Detection

    /// Ô nhập có tự điền gợi ý thì cần cách chèn riêng, bất kể thuộc app nào.
    private func modeForFocusedField() -> InjectionMode? {
        guard let field = AXUIElement.focused else { return nil }

        switch field.string(of: kAXIdentifierAttribute) {
        // Không dựa vào bundle ID: từ macOS 27 Spotlight chạy trong com.apple.campo ("Siri AI")
        case "SpotlightSearchField": return .spotlight
        // Safari, Firefox / Zen
        case "WEB_BROWSER_ADDRESS_AND_SEARCH_FIELD", "urlbar-input": return .addressBar
        default: break
        }

        switch field.string(of: kAXDescriptionAttribute) {
        // Chrome, Edge, Brave, Opera
        case "Address and search bar", "Address field": return .addressBar
        default: return nil
        }
    }
}
