#if os(iOS) && canImport(SwiftUI)
import SwiftUI

public extension HaRGB {
    var color: Color {
        Color(.sRGB, red: Double(red) / 255, green: Double(green) / 255,
              blue: Double(blue) / 255, opacity: 1)
    }
}

private extension HaTypeRole {
    var relativeTextStyle: Font.TextStyle {
        switch self {
        case .display, .heading1: .largeTitle
        case .heading2: .title
        case .heading3: .title2
        case .heading4: .title3
        case .bodyLarge, .body: .body
        case .bodySmall: .subheadline
        case .caption: .caption
        case .label, .button: .callout
        }
    }

    var fontWeight: Font.Weight {
        switch weight {
        case 300: .light
        case 500: .medium
        case 600: .semibold
        case 700: .bold
        default: .regular
        }
    }
}

private struct HaTypographyModifier: ViewModifier {
    let role: HaTypeRole
    @ScaledMetric private var size: CGFloat

    init(role: HaTypeRole) {
        self.role = role
        _size = ScaledMetric(wrappedValue: role.pointSize, relativeTo: role.relativeTextStyle)
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: role.fontWeight))
    }
}

public extension View {
    /// Uses native SF Pro and scales the reference size with Dynamic Type.
    /// The role's tracking and line-height values remain export/reference metadata.
    func haTypography(_ role: HaTypeRole) -> some View {
        modifier(HaTypographyModifier(role: role))
    }

    /// Applies the studio's existing two-layer soft shadow to an opaque surface.
    func haSoftShadow(lifted: Bool = false) -> some View {
        let layers = lifted ? HaTokens.Shadow.lifted : HaTokens.Shadow.rest
        return shadow(color: .black.opacity(layers[0].opacity),
                      radius: layers[0].radius, y: layers[0].y)
            .shadow(color: .black.opacity(layers[1].opacity),
                    radius: layers[1].radius, y: layers[1].y)
    }
}
#endif
