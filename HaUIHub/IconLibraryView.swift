import SwiftUI
import UIKit

struct IconLibraryView: View {
    @State private var catalog: IconCatalog?
    @State private var isLoading = true

    var body: some View {
        StudioPage {
            StudioHeader(
                title: "Icons & Emoji",
                description: "Browse 24,000 interface icons and social logos, plus Unicode emoji."
            )

            if isLoading {
                ProgressView("Loading icons…")
                    .tint(StudioTheme.canvas)
                    .paperCard()
            } else if let catalog {
                IconCatalogGrid(catalog: catalog)
            } else {
                Text("The bundled icon catalogue could not be loaded.")
                    .paperCard()
            }

            NavigationLink {
                StudioWebPage(resource: "icons", title: "Icons webpage")
            } label: {
                Label("Open icons webpage", systemImage: "globe")
                    .font(.headline)
                    .paperCard()
            }
            .buttonStyle(.plain)
        }
        .navigationTitle("Icons & Emoji")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(StudioTheme.canvas, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tint(StudioTheme.paper)
        .task {
            guard isLoading else { return }
            let result = await Task.detached(priority: .userInitiated) { IconCatalog.bundled }.value
            guard !Task.isCancelled else { return }
            catalog = result
            isLoading = false
        }
    }
}

private struct IconCatalogGrid: View {
    let catalog: IconCatalog
    @State private var activeSet = IconSet.interface
    @State private var group: String?
    @State private var query = ""
    @State private var visibleCount = 48
    @State private var copyStatus = ""
    @Environment(\.dynamicTypeSize) private var dynamicType

    private var columns: [GridItem] {
        [GridItem(dynamicType.isAccessibilitySize ? .flexible() : .adaptive(minimum: 106), spacing: 8)]
    }

    var body: some View {
        let results = catalog.filtered(in: activeSet, group: group, query: query)

        VStack(alignment: .leading, spacing: 14) {
            if dynamicType.isAccessibilitySize {
                setPicker.pickerStyle(.menu)
            } else {
                setPicker.pickerStyle(.segmented)
            }

            TextField("Search icons and emoji", text: $query)
                .textFieldStyle(.roundedBorder)
                .submitLabel(.search)
            Picker("Category", selection: $group) {
                Text("All categories").tag(nil as String?)
                ForEach(catalog.groups(in: activeSet), id: \.self) { item in
                    Text(item).tag(Optional(item))
                }
            }
            .pickerStyle(.menu)

            Text(activeSet == .emoji ? "Tap an emoji to copy it. Appearance depends on your device’s emoji font." : "Tap an icon to copy its name.")
                .font(.footnote)

            if !copyStatus.isEmpty {
                Text(copyStatus)
                    .font(.subheadline.weight(.semibold))
            }

            if results.isEmpty {
                Text("No matching icons or emoji.")
                    .font(.subheadline)
            } else {
                Text("Showing \(min(visibleCount, results.count)) of \(results.count)")
                    .font(.footnote)
                    .foregroundStyle(StudioTheme.section)

                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(results.prefix(visibleCount)) { item in
                        Button {
                            UIPasteboard.general.string = item.copyValue
                            copyStatus = "Copied \(item.name)."
                            UIAccessibility.post(notification: .announcement, argument: copyStatus)
                        } label: {
                            IconCatalogCell(item: item)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(item.name)
                        .accessibilityHint(activeSet == .emoji ? "Copies the emoji." : "Copies the icon name.")
                    }
                }

                if results.count > visibleCount {
                    Button("Show more") { visibleCount += 48 }
                        .buttonStyle(.bordered)
                }
            }
        }
        .paperCard()
        .tint(StudioTheme.canvas)
        .environment(\.colorScheme, .light)
        .onChange(of: activeSet) {
            group = nil
            resetResults()
        }
        .onChange(of: group) { resetResults() }
        .onChange(of: query) { resetResults() }
    }

    private var setPicker: some View {
        Picker("Icon set", selection: $activeSet) {
            ForEach(IconSet.allCases, id: \.self) { set in
                Text(set.rawValue).tag(set)
            }
        }
    }

    private func resetResults() {
        visibleCount = 48
        copyStatus = ""
    }
}

private struct IconCatalogCell: View {
    let item: CatalogIcon
    @ScaledMetric(relativeTo: .title2) private var symbolSize: CGFloat = 30

    var body: some View {
        VStack(spacing: 7) {
            if let glyph = item.glyph {
                Text(glyph)
                    .font(.system(size: symbolSize))
            } else if let artwork = Self.artwork(for: item) {
                Image(uiImage: artwork)
                    .resizable()
                    .scaledToFit()
                    .frame(width: symbolSize, height: symbolSize)
            }

            Text(item.name)
                .font(.caption)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, minHeight: 79)
        .padding(7)
        .foregroundStyle(StudioTheme.ink)
        .background(StudioTheme.mist, in: RoundedRectangle(cornerRadius: 10))
        .contentShape(Rectangle())
    }

    private static let sheetCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 8
        return cache
    }()

    private static func artwork(for item: CatalogIcon) -> UIImage? {
        guard let root = Bundle.main.resourceURL?.appendingPathComponent("StudioWeb/icon-assets") else {
            return nil
        }
        if let image = item.image {
            return UIImage(contentsOfFile: root.appendingPathComponent(image).path)
        }
        guard let sprite = item.sprite else { return nil }

        let key = sprite.file as NSString
        let sheet: UIImage
        if let cached = sheetCache.object(forKey: key) {
            sheet = cached
        } else if let loaded = UIImage(contentsOfFile: root.appendingPathComponent(sprite.file).path) {
            sheet = loaded
            sheetCache.setObject(loaded, forKey: key)
        } else {
            return nil
        }

        let size = CatalogIcon.Sprite.tileSize
        let rect = CGRect(x: sprite.column * size, y: sprite.row * size, width: size, height: size)
        guard let tile = sheet.cgImage?.cropping(to: rect) else { return nil }
        return UIImage(cgImage: tile)
    }
}
