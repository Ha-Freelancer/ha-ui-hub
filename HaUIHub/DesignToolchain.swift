import Foundation

struct DesignToolchain {
    let content: StudioContent

    var recommendedPairs: [ContrastResult] {
        content.swatches.compactMap { background in
            guard let foreground = content.swatches.first(where: { $0.token == background.on }) else {
                return nil
            }
            return ContrastResult(foreground: foreground, background: background)
        }
    }

    func tokenData() throws -> Data {
        var colours: [String: Any] = [:]
        for swatch in content.swatches {
            guard let components = ContrastResult.rgb(swatch.hex) else {
                throw TokenError.invalidValue(swatch.token)
            }
            guard colours[swatch.token] == nil else {
                throw TokenError.duplicateName(swatch.token)
            }
            colours[swatch.token] = [
                "$type": "color",
                "$description": swatch.usage,
                "$value": ["colorSpace": "srgb", "components": components, "alpha": 1]
            ]
        }

        var typography: [String: Any] = [:]
        for role in content.typeRoles {
            let name = role.role.lowercased().replacingOccurrences(of: " ", with: "-")
            guard let size = Double(role.px), size.isFinite, size > 0,
                  let lineHeight = Double(role.line), lineHeight.isFinite, lineHeight > 0,
                  let tracking = Double(role.tracking.replacingOccurrences(of: "em", with: "")),
                  (tracking * size).isFinite else {
                throw TokenError.invalidValue(name)
            }
            guard typography[name] == nil else {
                throw TokenError.duplicateName(name)
            }
            typography[name] = [
                "$type": "typography",
                "$value": [
                    "fontFamily": "SF Pro",
                    "fontSize": ["value": size, "unit": "px"],
                    "fontWeight": role.cssWeight,
                    "letterSpacing": ["value": tracking * size, "unit": "px"],
                    "lineHeight": lineHeight
                ]
            ]
        }

        return try JSONSerialization.data(
            withJSONObject: ["colour": colours, "typography": typography],
            options: [.prettyPrinted, .sortedKeys]
        )
    }
}

private enum TokenError: LocalizedError {
    case invalidValue(String)
    case duplicateName(String)

    var errorDescription: String? {
        switch self {
        case .invalidValue(let name): "Invalid token value for \(name)."
        case .duplicateName(let name): "Duplicate token name \(name)."
        }
    }
}

struct ContrastResult {
    static let normalTextMinimum = 4.5

    let foreground: Swatch
    let background: Swatch
    let ratio: Double

    var passes: Bool { ratio >= Self.normalTextMinimum }

    init?(foreground: Swatch, background: Swatch) {
        guard let fg = Self.rgb(foreground.hex), let bg = Self.rgb(background.hex) else {
            return nil
        }
        let first = Self.luminance(fg)
        let second = Self.luminance(bg)
        self.foreground = foreground
        self.background = background
        ratio = (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    fileprivate static func rgb(_ hex: String) -> [Double]? {
        let digits = hex.dropFirst()
        guard hex.first == "#", digits.utf8.count == 6,
              digits.utf8.allSatisfy({ (48...57).contains($0) || (65...70).contains($0) || (97...102).contains($0) }),
              let value = UInt32(digits, radix: 16) else {
            return nil
        }
        return [16, 8, 0].map { Double((value >> $0) & 255) / 255 }
    }

    private static func luminance(_ channels: [Double]) -> Double {
        let linear = channels.map { channel in
            channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        return linear[0] * 0.2126 + linear[1] * 0.7152 + linear[2] * 0.0722
    }
}
