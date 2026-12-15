import CoreText
import SwiftUI
import UIKit

struct TypographyView: View {
    let content: StudioContent
    @State private var selectedRole = "Display"

    private var role: TypeRole? {
        content.typeRoles.first { $0.id == selectedRole } ?? content.typeRoles.first
    }

    var body: some View {
        StudioPage {
            VStack(alignment: .leading, spacing: 10) {
                Text("Typography")
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Text("Compare IBM Plex Sans and Apple’s SF Pro, then browse the studio type scale.")
                    .foregroundStyle(StudioTheme.mist)
            }

            DisplayTypeSpecimens()

            NavigationLink {
                StudioWebPage(resource: "typography", title: "Typography webpage")
            } label: {
                Label("Open typography webpage", systemImage: "globe")
                    .font(.headline)
                    .paperCard()
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 16) {
                SectionHeading("Studio type scale")
                Picker("Type role", selection: $selectedRole) {
                    ForEach(content.typeRoles) { item in
                        Text(item.role).tag(item.id)
                    }
                }
                .tint(StudioTheme.canvas)

                if let role {
                    TypeSpecimen(role: role)
                }
            }
            .paperCard()

            VStack(alignment: .leading, spacing: 12) {
                SectionHeading("Weights")
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(content.weights) { weight in
                        Text("\(weight.label) · \(weight.value)")
                            .font(.body.weight(StudioTheme.fontWeight(weight.value)))
                    }
                }
                .paperCard()
            }
        }
    }
}

private struct DisplayTypeSpecimens: View {
    @State private var face = SpecimenFace.google
    @State private var actualSize = false
    @Environment(\.dynamicTypeSize) private var dynamicType
    @ScaledMetric(relativeTo: .largeTitle) private var fittedTitleSize: CGFloat = 58

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if dynamicType.isAccessibilitySize {
                fontPicker
                    .pickerStyle(.menu)
            } else {
                fontPicker
                    .pickerStyle(.segmented)
            }

            Toggle("Show actual size", isOn: $actualSize)
            Text("\(face.family) · 1 rem = 16 pt in these SwiftUI specimens")
                .font(.footnote)

            ForEach(DisplayTypeRole.allCases, id: \.self) { role in
                Divider()
                VStack(alignment: .leading, spacing: 10) {
                    Text("\(role.rawValue) · \(role.rem) rem · \(role.isBold ? "Bold" : "Regular") · \(role.lineHeight.formatted())× line height")
                        .font(.subheadline.weight(.semibold))
                    if actualSize {
                        ScrollView(.horizontal) {
                            AutoLayoutTypeLabel(
                                text: role.sample,
                                font: face.font(size: CGFloat(role.rem) * 16, bold: role.isBold),
                                lineHeight: role.lineHeight,
                                wraps: false
                            )
                            .fixedSize()
                        }
                    } else {
                        AutoLayoutTypeLabel(
                            text: role.sample,
                            font: face.font(size: fittedTitleSize * CGFloat(role.rem) / 51, bold: role.isBold),
                            lineHeight: role.lineHeight
                        )
                    }
                }
            }
        }
        .paperCard()
        .tint(StudioTheme.canvas)
        .environment(\.colorScheme, .light)
    }

    private var fontPicker: some View {
        Picker("Font style", selection: $face) {
            ForEach(SpecimenFace.allCases, id: \.self) { option in
                Text(option.rawValue).tag(option)
            }
        }
    }
}

private enum DisplayTypeRole: String, CaseIterable {
    case title = "Title"
    case header = "Main header"
    case body = "Body text"

    var rem: Int {
        switch self {
        case .title: 51
        case .header: 30
        case .body: 21
        }
    }

    var isBold: Bool { self != .body }

    var lineHeight: CGFloat {
        switch self {
        case .title: 1.1
        case .header: 1.15
        case .body: 1.55
        }
    }

    var sample: String {
        switch self {
        case .title: "Make it clear."
        case .header: "Type sets the tone."
        case .body: "Good typography makes every word easier to read."
        }
    }
}

private enum SpecimenFace: String, CaseIterable {
    case google = "Google font"
    case apple = "Apple font"

    var family: String { self == .google ? "IBM Plex Sans" : "SF Pro" }

    private static let registeredGoogleFonts = Set(
        [(file: "IBMPlexSans-Regular", name: "IBMPlexSans"), (file: "IBMPlexSans-Bold", name: "IBMPlexSans-Bold")]
            .filter { font in
                guard let url = Bundle.main.url(forResource: font.file, withExtension: "ttf", subdirectory: "StudioWeb/fonts") else {
                    return false
                }
                return CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) || UIFont(name: font.name, size: 16) != nil
            }
            .map { $0.name }
    )

    func font(size: CGFloat, bold: Bool) -> UIFont {
        if self == .google {
            let name = bold ? "IBMPlexSans-Bold" : "IBMPlexSans"
            if Self.registeredGoogleFonts.contains(name), let font = UIFont(name: name, size: size) {
                return font
            }
        }
        return .systemFont(ofSize: size, weight: bold ? .bold : .regular)
    }
}

private struct AutoLayoutTypeLabel: UIViewRepresentable {
    let text: String
    let font: UIFont
    let lineHeight: CGFloat
    var wraps = true
    var tracking: CGFloat = 0

    private var minimumLineHeight: CGFloat {
        max(font.lineHeight, font.pointSize * lineHeight)
    }

    func makeUIView(context: Context) -> Container { Container(frame: .zero) }

    func updateUIView(_ view: Container, context: Context) {
        let label = view.label
        label.numberOfLines = wraps ? 0 : 1
        label.lineBreakMode = wraps ? .byWordWrapping : .byClipping

        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = minimumLineHeight
        paragraph.lineBreakMode = label.lineBreakMode
        label.attributedText = NSAttributedString(string: text, attributes: [
            .font: font,
            .foregroundColor: UIColor(StudioTheme.ink),
            .paragraphStyle: paragraph,
            .kern: tracking
        ])
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: Container, context: Context) -> CGSize? {
        let availableWidth = proposal.width.flatMap { wraps && $0.isFinite ? $0 : nil }
        if availableWidth == 0 { return .zero }
        let width = availableWidth ?? .greatestFiniteMagnitude
        let measured = uiView.label.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: availableWidth ?? ceil(measured.width), height: ceil(max(measured.height, minimumLineHeight)))
    }

    final class Container: UIView {
        let label = UILabel()

        override init(frame: CGRect) {
            super.init(frame: frame)
            label.translatesAutoresizingMaskIntoConstraints = false
            label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            addSubview(label)
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: leadingAnchor),
                label.trailingAnchor.constraint(equalTo: trailingAnchor),
                label.topAnchor.constraint(equalTo: topAnchor),
                label.bottomAnchor.constraint(equalTo: bottomAnchor)
            ])
        }

        required init?(coder: NSCoder) { return nil }
    }
}

private struct TypeSpecimen: View {
    let role: TypeRole
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    var body: some View {
        AutoLayoutTypeLabel(
            text: role.sample,
            font: .systemFont(ofSize: role.size * scale, weight: weight),
            lineHeight: CGFloat(Double(role.line) ?? 1),
            tracking: role.letterSpacing * scale
        )

        Text("\(role.px) pt · \(role.weight)")
            .font(.subheadline.monospacedDigit())
        Text("Web reference · \(role.rem) rem · \(role.line) line height · \(role.tracking) tracking")
            .font(.footnote)
    }

    private var weight: UIFont.Weight {
        switch role.cssWeight {
        case 300: .light
        case 500: .medium
        case 600: .semibold
        case 700: .bold
        default: .regular
        }
    }
}

struct ShadowsView: View {
    let content: StudioContent
    @State private var lifted = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        StudioPage {
            StudioHeader(title: "Soft shadows", description: "Compare the studio’s resting and lifted surfaces.")

            VStack(alignment: .leading, spacing: 22) {
                Toggle("Lift sample", isOn: $lifted)
                    .tint(StudioTheme.canvas)

                RoundedRectangle(cornerRadius: 18)
                    .fill(StudioTheme.paper)
                    .frame(width: 130, height: 82)
                    .overlay {
                        RoundedRectangle(cornerRadius: 18)
                            .strokeBorder(StudioTheme.ink.opacity(0.10))
                    }
                    .studioShadow(lifted: lifted)
                    .offset(y: lifted && !reduceMotion ? -2 : 0)
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: lifted)
                    .frame(maxWidth: .infinity, minHeight: 125)
                    .accessibilityHidden(true)

                Text(lifted ? "Lift CSS reference" : "Rest CSS reference")
                    .font(.headline)
                Text(lifted ? content.shadowTokens.lift : content.shadowTokens.rest)
                    .font(.footnote.monospaced())
                    .textSelection(.enabled)
            }
            .paperCard()

            VStack(alignment: .leading, spacing: 12) {
                SectionHeading("Shadow rules")
                VStack(alignment: .leading, spacing: 15) {
                    ForEach(content.shadowRules) { rule in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(rule.rule).font(.headline)
                            Text(rule.spec).font(.subheadline)
                        }
                    }
                }
                .paperCard()
            }
        }
    }
}

struct ColoursView: View {
    let swatches: [Swatch]
    @State private var copiedToken: String?
    @Environment(\.dynamicTypeSize) private var dynamicType

    private var columns: [GridItem] {
        [GridItem(dynamicType.isAccessibilitySize ? .flexible() : .adaptive(minimum: 255), spacing: 12)]
    }

    var body: some View {
        StudioPage {
            StudioHeader(title: "Brand colours", description: "Browse the studio palette and tap a swatch to copy its hex value.")

            ForEach(SwatchGroup.allCases) { group in
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(group.rawValue)
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(swatches.filter { $0.group == group }) { swatch in
                            Button {
                                UIPasteboard.general.string = swatch.hex
                                copiedToken = swatch.id
                                UIAccessibility.post(notification: .announcement, argument: "Copied \(swatch.hex)")
                            } label: {
                                swatchCard(swatch)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("\(swatch.name), \(swatch.hex)")
                            .accessibilityHint("\(swatch.usage) Double-tap to copy the hex value.")
                        }
                    }
                }
            }
        }
    }

    private func swatchCard(_ swatch: Swatch) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 8) {
                Text(swatch.name)
                    .font(.headline)
                HStack {
                    Text(swatch.hex)
                        .font(.subheadline.monospaced())
                    Spacer(minLength: 0)
                    Image(systemName: copiedToken == swatch.id ? "checkmark" : "doc.on.doc")
                        .accessibilityHidden(true)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 85, alignment: .bottomLeading)
            .foregroundStyle(swatch.foreground)
            .background(swatch.colour, in: RoundedRectangle(cornerRadius: 12))

            Text(swatch.usage)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 170, alignment: .topLeading)
        .foregroundStyle(StudioTheme.ink)
        .background(StudioTheme.paper, in: RoundedRectangle(cornerRadius: 20))
    }
}
