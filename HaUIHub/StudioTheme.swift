import SwiftUI

enum StudioTheme {
    static let canvas = colour("canvas", fallback: "#3B35AF")
    static let section = colour("section", fallback: "#32288C")
    static let night = colour("night", fallback: "#221C62")
    static let periwinkle = colour("periwinkle", fallback: "#A39EE0")
    static let mist = colour("mist", fallback: "#D9D6F2")
    static let paper = colour("paper", fallback: "#F6F3EC")
    static let ink = colour("ink", fallback: "#1B1740")
    static let brass = colour("brass", fallback: "#D4A24C")

    private static func colour(_ token: String, fallback: String) -> Color {
        let swatch = StudioContent.bundled?.swatches.first { $0.token == token }
        return Color(studioHex: swatch?.hex ?? fallback)
    }

    static func fontWeight(_ value: Int) -> Font.Weight {
        switch value {
        case 300: .light
        case 500: .medium
        case 600: .semibold
        case 700: .bold
        default: .regular
        }
    }
}

extension Color {
    init(studioHex: String) {
        let value = UInt32(studioHex.dropFirst(), radix: 16) ?? 0
        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
            opacity: 1
        )
    }
}

extension Swatch {
    var colour: Color { Color(studioHex: hex) }
    var foreground: Color { on == "paper" ? StudioTheme.paper : StudioTheme.ink }
}

extension TypeRole {
    var fontWeight: Font.Weight { StudioTheme.fontWeight(cssWeight) }
}

extension View {
    func studioShadow(lifted: Bool = false) -> some View {
        let black = Color.black.opacity(lifted ? 0.12 : 0.06)
        return shadow(color: black, radius: lifted ? 4 : 2, y: lifted ? 2 : 1)
            .shadow(color: black, radius: lifted ? 32 : 16, y: lifted ? 12 : 6)
    }

    func paperCard() -> some View {
        padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(StudioTheme.ink)
            .background {
                RoundedRectangle(cornerRadius: 20)
                    .fill(StudioTheme.paper)
                    .studioShadow()
            }
    }
}

struct StudioPage<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                content
            }
            .frame(maxWidth: 900, alignment: .leading)
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .foregroundStyle(StudioTheme.paper)
        .background(StudioTheme.canvas.ignoresSafeArea())
    }
}

struct StudioHeader: View {
    let title: String
    let description: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(.largeTitle, weight: .light))
                .accessibilityAddTraits(.isHeader)
            Text(description)
                .font(.body)
                .foregroundStyle(StudioTheme.mist)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct SectionHeading: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.title2.weight(.semibold))
            .accessibilityAddTraits(.isHeader)
    }
}
