import Foundation

/// An opaque, eight-bit sRGB colour independent of SwiftUI.
public struct HaRGB: Equatable, Hashable, Sendable {
    public let red: UInt8
    public let green: UInt8
    public let blue: UInt8

    public init(red: UInt8, green: UInt8, blue: UInt8) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    /// Accepts exactly #RRGGBB (case-insensitive); rejects malformed input.
    public init?(hex: String) {
        let bytes = Array(hex.utf8)
        guard bytes.count == 7, bytes.first == 35,
              bytes.dropFirst().allSatisfy({
                  (48...57).contains($0) || (65...70).contains($0) || (97...102).contains($0)
              }),
              let value = UInt32(hex.dropFirst(), radix: 16) else { return nil }
        self.init(red: UInt8((value >> 16) & 255),
                  green: UInt8((value >> 8) & 255),
                  blue: UInt8(value & 255))
    }

    public var hex: String {
        String(format: "#%02X%02X%02X", Int(red), Int(green), Int(blue))
    }

    /// WCAG relative luminance of the opaque sRGB value.
    public var relativeLuminance: Double {
        func linear(_ channel: UInt8) -> Double {
            let s = Double(channel) / 255
            return s <= 0.04045 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    /// WCAG contrast ratio in the range 1...21 for two opaque colours.
    /// This does not measure contrast after a translucent surface is composited.
    public func contrastRatio(against other: HaRGB) -> Double {
        let first = relativeLuminance
        let second = other.relativeLuminance
        return (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }
}

/// Base values from StudioContent.json and the existing pattern catalogue.
/// The primary action and icon tile are additional package-level brand tokens.
public enum HaTokens {
    public enum Palette {
        public static let canvas = HaRGB(red: 0x3B, green: 0x35, blue: 0xAF)
        public static let section = HaRGB(red: 0x32, green: 0x28, blue: 0x8C)
        public static let night = HaRGB(red: 0x22, green: 0x1C, blue: 0x62)
        public static let ink = HaRGB(red: 0x1B, green: 0x17, blue: 0x40)
        public static let periwinkle = HaRGB(red: 0xA3, green: 0x9E, blue: 0xE0)
        public static let mist = HaRGB(red: 0xD9, green: 0xD6, blue: 0xF2)
        public static let paper = HaRGB(red: 0xF6, green: 0xF3, blue: 0xEC)
        public static let brass = HaRGB(red: 0xD4, green: 0xA2, blue: 0x4C)
        public static let primaryAction = HaRGB(red: 0x06, green: 0x10, blue: 0xFC)
        public static let iconTile = HaRGB(red: 0x9D, green: 0xAC, blue: 0xFB)
        public static let white = HaRGB(red: 255, green: 255, blue: 255)
    }

    public enum Spacing {
        public static let zero: CGFloat = 0
        public static let xs: CGFloat = 4
        public static let sm: CGFloat = 8
        public static let md: CGFloat = 12
        public static let lg: CGFloat = 16
        public static let xl: CGFloat = 24
        public static let xxl: CGFloat = 32
        public static let xxxl: CGFloat = 48
        public static let huge: CGFloat = 64
        public static let scale = [zero, xs, sm, md, lg, xl, xxl, xxxl, huge]
    }

    public enum Radius {
        public static let small: CGFloat = 12
        public static let control: CGFloat = 16
        public static let card: CGFloat = 20
        public static let panel: CGFloat = 24
    }

    public enum Control {
        public static let minimumTouchTarget: CGFloat = 44
        public static let standardHeight: CGFloat = 52
        public static let focusStroke: CGFloat = 2
    }

    public struct ShadowLayer: Equatable, Sendable {
        public let opacity: Double
        public let radius: CGFloat
        public let y: CGFloat
    }

    public enum Shadow {
        // Two-layer shadow recipes match StudioTheme.studioShadow.
        public static let rest = [
            ShadowLayer(opacity: 0.06, radius: 2, y: 1),
            ShadowLayer(opacity: 0.06, radius: 16, y: 6)
        ]
        public static let lifted = [
            ShadowLayer(opacity: 0.12, radius: 4, y: 2),
            ShadowLayer(opacity: 0.12, radius: 32, y: 12)
        ]
    }
}

/// Reference roles from StudioContent.json (16-point reference for one rem).
/// Point sizes are design reference values; the SwiftUI modifier scales them.
public enum HaTypeRole: String, CaseIterable, Sendable {
    case display, heading1, heading2, heading3, heading4
    case bodyLarge, body, bodySmall, caption, label, button

    public var pointSize: CGFloat {
        switch self {
        case .display: 64
        case .heading1: 48
        case .heading2: 36
        case .heading3: 28
        case .heading4: 22
        case .bodyLarge: 18
        case .body: 16
        case .bodySmall: 14
        case .caption: 12
        case .label: 13
        case .button: 15
        }
    }

    public var weight: Int {
        switch self {
        case .display: 300
        case .heading1, .heading2, .heading3, .heading4, .label: 600
        case .bodyLarge, .body, .bodySmall: 400
        case .caption, .button: 500
        }
    }

    public var lineHeightMultiplier: Double {
        switch self {
        case .display: 1.05
        case .heading1: 1.1
        case .heading2: 1.15
        case .heading3, .label: 1.2
        case .heading4: 1.3
        case .bodyLarge: 1.6
        case .body: 1.55
        case .bodySmall: 1.5
        case .caption: 1.4
        case .button: 1
        }
    }

    public var trackingEm: Double {
        switch self {
        case .display: -0.03
        case .heading1: -0.025
        case .heading2: -0.02
        case .heading3: -0.015
        case .heading4: -0.01
        case .bodyLarge, .body: 0
        case .bodySmall: 0.005
        case .caption: 0.02
        case .label: 0.08
        case .button: 0.01
        }
    }
}

/// Internal state shared by the native button and its tests.
struct HaButtonState: Equatable, Sendable {
    let isEnabled: Bool
    let isLoading: Bool

    var allowsActivation: Bool { isEnabled && !isLoading }
}
