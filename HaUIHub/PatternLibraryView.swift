import SwiftUI
import UIKit

struct PatternLibraryView: View {
    var body: some View {
        StudioPage {
            StudioHeader(title: "Design Patterns", description: "Explore cards, responsive layouts, device presets, and surface effects.")
            if let catalog = PatternCatalog.bundled {
                ForEach(catalog.topics) { topic in
                    NavigationLink {
                        PatternTopicView(topic: topic, catalog: catalog)
                    } label: {
                        VStack(alignment: .leading, spacing: 7) {
                            Label(topic.title, systemImage: topic.icon).font(.headline)
                            Text(topic.detail).font(.subheadline)
                        }
                        .paperCard()
                    }
                    .buttonStyle(.plain)
                }
            } else {
                Text("The bundled design patterns could not be loaded.").paperCard()
            }
            NavigationLink {
                StudioWebPage(resource: "patterns", title: "Design Patterns webpage")
            } label: {
                Label("Open Design Patterns webpage", systemImage: "globe").paperCard()
            }
            .buttonStyle(.plain)
        }
        .patternNavigation("Design Patterns")
    }
}

private struct PatternTopicView: View {
    let topic: PatternCatalog.Topic
    let catalog: PatternCatalog

    var body: some View {
        StudioPage {
            StudioHeader(title: topic.title, description: topic.detail)
            switch topic.id {
            case "cards": PatternCards(cards: catalog.cards)
            case "errors": PatternCards(cards: catalog.cards.filter { $0.tone == "error" || $0.id == "offline" })
            case "images": PatternImages(profiles: catalog.profiles)
            case "layout": SpacingLab(values: catalog.spacing)
            case "grids": GridLab(catalog: catalog)
            case "breakpoints": DeviceLab(catalog: catalog)
            case "shadows": SurfaceLab()
            default: EmptyView()
            }

            NavigationLink {
                StudioWebPage(resource: "pattern-\(topic.id)", title: "\(topic.title) webpage")
            } label: {
                Label("Open webpage", systemImage: "globe").paperCard()
            }
            .buttonStyle(.plain)
        }
        .patternNavigation(topic.title)
    }
}

private extension View {
    func patternNavigation(_ title: String) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(StudioTheme.canvas, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .tint(StudioTheme.paper)
    }
}

private struct PatternCards: View {
    let cards: [PatternCatalog.Card]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let columns = [GridItem(typeSize.isAccessibilitySize ? .flexible() : .adaptive(minimum: 255), spacing: 12)]
        LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
            ForEach(cards) { card in CardExample(card: card) }
        }
    }
}

private struct CardExample: View {
    let card: PatternCatalog.Card
    @State private var result: String?
    @State private var isWorking = false

    private var accent: Color {
        switch card.tone {
        case "error": Color(studioHex: "#A12637")
        case "warning": Color(studioHex: "#775000")
        case "success": Color(studioHex: "#176343")
        default: StudioTheme.canvas
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if card.tone == "error" || card.tone == "warning" {
                HStack(alignment: .top, spacing: 10) {
                    badge
                    copy
                }
            } else {
                badge
                copy
            }
            if let action = card.action {
                if isWorking {
                    ProgressView("Retrying…").tint(accent)
                } else {
                    Button(result == nil ? action : "Reset example") {
                        if result != nil {
                            result = nil
                        } else if action == "Retry" {
                            isWorking = true
                        } else {
                            result = action == "Dismiss" ? "Message dismissed in this demo." : "\(action) selected in this demo."
                        }
                    }
                    .buttonStyle(.bordered)
                    .tint(accent)
                }
            } else if card.id == "loading" {
                ProgressView().tint(accent).accessibilityLabel("Loading example")
            }
            if let result {
                Text(result).font(.footnote.weight(.semibold))
            }
        }
        .paperCard()
        .task(id: isWorking) {
            guard isWorking else { return }
            do {
                try await Task.sleep(for: .milliseconds(550))
                result = "Retry succeeded in this demo."
                isWorking = false
            } catch {
                isWorking = false
            }
        }
    }

    private var badge: some View {
        Image(systemName: card.id == "payment" ? "creditcard.fill" : card.icon)
            .font(.title2)
            .foregroundStyle(accent)
            .frame(width: 44, height: 44)
            .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: card.id == "profile" ? 22 : 12))
            .accessibilityHidden(true)
    }

    private var copy: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(card.title).font(.headline).accessibilityAddTraits(.isHeader)
            if let value = card.value {
                Text(value).font(.largeTitle.weight(.semibold)).monospacedDigit()
            }
            Text(card.detail).font(.subheadline)
        }
    }
}

private struct PatternImages: View {
    let profiles: [PatternCatalog.Profile]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Text("Fictional profiles illustrating employee cards. Company names are context for the examples.")
            .font(.subheadline)
        LazyVGrid(columns: [GridItem(typeSize.isAccessibilitySize ? .flexible() : .adaptive(minimum: 250), spacing: 14)], spacing: 14) {
            ForEach(Array(profiles.enumerated()), id: \.element.id) { index, profile in
                VStack(alignment: .leading, spacing: 12) {
                    Text(profile.style).font(.caption.weight(.semibold))
                    switch profile.id {
                    case "maya":
                        PortraitExample(index: index).frame(height: 170)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        profileText(profile)
                    case "andre":
                        PortraitExample(index: index)
                            .frame(height: 205)
                            .overlay(alignment: .bottomLeading) {
                                profileText(profile).padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .foregroundStyle(StudioTheme.paper)
                                    .background(StudioTheme.night.opacity(0.88))
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    case "priya":
                        HStack(alignment: .top, spacing: 12) {
                            PortraitExample(index: index).frame(width: 82, height: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            profileText(profile)
                        }
                    default:
                        PortraitExample(index: index).frame(width: 76, height: 76).clipShape(Circle())
                        profileText(profile)
                    }
                }
                .paperCard()
            }
        }
        HStack(spacing: 8) {
            ForEach(profiles.indices, id: \.self) { index in
                PortraitExample(index: index).frame(width: 44, height: 44).clipShape(Circle())
            }
        }
        .accessibilityLabel("Example avatar group")
        .paperCard()
    }

    private func profileText(_ profile: PatternCatalog.Profile) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(profile.name).font(.headline)
            Text("\(profile.role) · \(profile.company)").font(.subheadline)
        }
    }
}

private struct PortraitExample: View {
    let index: Int
    private static let tiles: [UIImage] = {
        guard let url = Bundle.main.url(forResource: "portraits", withExtension: "png", subdirectory: "StudioWeb/pattern-assets"),
              let image = UIImage(contentsOfFile: url.path)?.cgImage else { return [] }
        let width = image.width / 2
        let height = image.height / 2
        return (0..<4).compactMap { index in
            let rect = CGRect(x: (index % 2) * width, y: (index / 2) * height, width: width, height: height)
            guard let tile = image.cropping(to: rect) else { return nil }
            return UIImage(cgImage: tile)
        }
    }()

    var body: some View {
        GeometryReader { geometry in
            if Self.tiles.indices.contains(index) {
                Image(uiImage: Self.tiles[index])
                    .resizable().scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
            } else {
                Color.clear.overlay { Image(systemName: "person.crop.circle.fill").font(.largeTitle) }
                    .background(StudioTheme.mist)
            }
        }
        .accessibilityHidden(true)
    }
}

private struct SpacingLab: View {
    let values: [Int]
    @State private var padding = 16
    @State private var margin = 24
    @State private var gap = 12
    @State private var mode = "Row"
    @State private var alignment = "Leading"

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Picker("Arrangement", selection: $mode) {
                ForEach(["Row", "Stack", "Adaptive"], id: \.self) { Text($0) }
            }
            Picker("Alignment", selection: $alignment) {
                ForEach(["Leading", "Center", "Trailing"], id: \.self) { Text($0) }
            }
            spacingPicker("Padding", selection: $padding)
            spacingPicker("Outer margin", selection: $margin)
            spacingPicker("Item gap", selection: $gap)
            ScrollView(.horizontal) {
                demo
                    .padding(CGFloat(padding))
                    .background(StudioTheme.mist, in: RoundedRectangle(cornerRadius: 8))
                    .padding(CGFloat(margin))
                    .frame(minWidth: 280, alignment: contentAlignment)
            }
            .background(StudioTheme.brass.opacity(0.24), in: RoundedRectangle(cornerRadius: 10))
            Text("Lavender shows inner padding. Brass shows the outer margin.")
                .font(.footnote)
        }
        .paperCard()
        .tint(StudioTheme.canvas)
    }

    private var contentAlignment: Alignment {
        switch alignment {
        case "Center": .center
        case "Trailing": .trailing
        default: .leading
        }
    }

    @ViewBuilder private var demo: some View {
        switch mode {
        case "Stack":
            VStack(spacing: CGFloat(gap)) { blocks }
        case "Adaptive":
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 66), spacing: CGFloat(gap))], spacing: CGFloat(gap)) { blocks }
                .frame(width: 215)
        default:
            HStack(spacing: CGFloat(gap)) { blocks }
        }
    }

    private var blocks: some View {
        ForEach(["Title", "Body", "Action"], id: \.self) { label in
            Text(label).font(.caption.weight(.semibold)).padding(10)
                .background(StudioTheme.canvas, in: RoundedRectangle(cornerRadius: 6))
                .foregroundStyle(StudioTheme.paper)
        }
    }

    private func spacingPicker(_ label: String, selection: Binding<Int>) -> some View {
        Picker(label, selection: selection) {
            ForEach(values, id: \.self) { Text("\($0) pt").tag($0) }
        }
    }
}

private struct GridLab: View {
    let catalog: PatternCatalog
    @State private var selected = "iPhone 15 / 16"
    @State private var mode = "Responsive columns"
    @State private var landscape = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Picker("Device viewport", selection: $selected) {
                ForEach(catalog.devices) { Text($0.name).tag($0.id) }
            }
            Picker("Grid style", selection: $mode) {
                ForEach(["Responsive columns", "Fixed cards", "Adaptive cards", "Editorial split"], id: \.self) { Text($0) }
            }
            Toggle("Swap width and height", isOn: $landscape)
            if let device = catalog.devices.first(where: { $0.id == selected }),
               let breakpoint = catalog.breakpoint(for: landscape ? device.height : device.width) {
                let width = landscape ? device.height : device.width
                Text("\(width) logical units · \(breakpoint.name) · \(breakpoint.columns) columns")
                    .font(.subheadline.weight(.semibold))
                grid(columns: breakpoint.columns)
                    .padding(CGFloat(breakpoint.margin) / 2)
                    .frame(maxWidth: CGFloat(width) * 0.65)
                    .background(StudioTheme.mist, in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .paperCard()
        .tint(StudioTheme.canvas)
    }

    @ViewBuilder private func grid(columns: Int) -> some View {
        if mode == "Editorial split" {
            Grid(horizontalSpacing: 6, verticalSpacing: 6) {
                GridRow {
                    tile("Lead").gridCellColumns(2)
                    tile("Aside")
                }
                GridRow { tile("One"); tile("Two"); tile("Three") }
            }
        } else {
            let items = mode == "Adaptive cards" ? [GridItem(.adaptive(minimum: 42), spacing: 6)]
                : Array(repeating: GridItem(.flexible(minimum: 0), spacing: 5), count: mode == "Fixed cards" ? 3 : columns)
            LazyVGrid(columns: items, spacing: 6) {
                ForEach(0..<(mode == "Responsive columns" ? columns : 6), id: \.self) { index in
                    tile(mode == "Responsive columns" ? "" : String(index + 1))
                }
            }
            .accessibilityLabel("Grid preview")
        }
    }

    private func tile(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(StudioTheme.paper)
            .background(StudioTheme.canvas, in: RoundedRectangle(cornerRadius: 4))
    }
}

private struct DeviceLab: View {
    let catalog: PatternCatalog
    @State private var family = "All"
    @State private var swapped = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading("Breakpoint ranges")
            ForEach(catalog.breakpoints.indices, id: \.self) { index in
                let item = catalog.breakpoints[index]
                let end = catalog.breakpoints.indices.contains(index + 1) ? catalog.breakpoints[index + 1].minimum - 1 : nil
                Text("\(item.name) · \(item.minimum)\(end.map { "–\($0)" } ?? "+") · \(item.columns) columns · \(item.margin) margin")
                    .font(.subheadline)
            }
        }
        .paperCard()

        VStack(alignment: .leading, spacing: 12) {
            Picker("Platform", selection: $family) {
                ForEach(["All", "iOS", "iPadOS", "macOS", "Android", "Desktop"], id: \.self) { Text($0) }
            }
            Toggle("Swap width and height", isOn: $swapped)
            Text("Reference viewport sizes in logical units. Scaling, zoom, split view, and Android display settings can change the available layout width.")
                .font(.footnote)
            ForEach(catalog.devices.filter { family == "All" || $0.family == family }) { device in
                let width = swapped ? device.height : device.width
                let height = swapped ? device.width : device.height
                VStack(alignment: .leading, spacing: 4) {
                    Text(device.name).font(.subheadline.weight(.semibold))
                    Text("\(device.family) · \(width) × \(height) · \(catalog.breakpoint(for: width)?.name ?? "")")
                        .font(.caption.monospacedDigit())
                }
                Divider()
            }
        }
        .paperCard()
        .tint(StudioTheme.canvas)
    }
}

private struct SurfaceLab: View {
    @State private var effect = "Raised"
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker("Shadow style", selection: $effect) {
                ForEach(["Flat", "Resting", "Raised", "Floating", "Inset", "Accent glow", "Liquid Glass"], id: \.self) { Text($0) }
            }
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(LinearGradient(colors: [StudioTheme.canvas, StudioTheme.periwinkle, StudioTheme.brass], startPoint: .topLeading, endPoint: .bottomTrailing))
                if effect == "Liquid Glass" {
                    glassSample
                } else {
                    let shape = RoundedRectangle(cornerRadius: 18)
                    Text(effect).font(.headline).padding(30)
                        .background {
                            if effect == "Inset" {
                                shape.fill(StudioTheme.paper.shadow(.inner(color: .black.opacity(0.32), radius: 9, x: 0, y: 4)))
                            } else {
                                shape.fill(StudioTheme.paper)
                                    .shadow(color: effect == "Accent glow" ? StudioTheme.canvas.opacity(0.65) : .black.opacity(effect == "Flat" ? 0 : 0.25),
                                            radius: effect == "Floating" ? 22 : effect == "Resting" ? 3 : 10,
                                            y: effect == "Floating" ? 14 : effect == "Resting" ? 1 : 4)
                            }
                        }
                }
            }
            .frame(minHeight: 210)
            Text("Liquid Glass uses the native effect when supported. The webpage illustrates it with backdrop blur.")
                .font(.footnote)
        }
        .paperCard()
        .tint(StudioTheme.canvas)
    }

    @ViewBuilder private var glassSample: some View {
        let shape = RoundedRectangle(cornerRadius: 18)
        let label = Label("Liquid Glass", systemImage: "drop").font(.headline).padding(28)
        if reduceTransparency {
            label.background(StudioTheme.paper, in: shape)
        } else {
            #if compiler(>=6.2)
            if #available(iOS 26.0, *) {
                label.glassEffect(.regular, in: shape)
            } else {
                label.background(.regularMaterial, in: shape)
            }
            #else
            label.background(.regularMaterial, in: shape)
            #endif
        }
    }
}
