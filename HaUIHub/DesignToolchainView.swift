import SwiftUI
import UniformTypeIdentifiers

struct DesignToolchainView: View {
    let content: StudioContent
    @Binding var selection: HubTab

    @State private var foregroundToken = "ink"
    @State private var backgroundToken = "paper"
    @State private var previewDisabled = false
    @State private var previewPressed = false
    @State private var exportDocument: TokenDocument?
    @State private var exporting = false
    @State private var exportError: String?

    private var toolchain: DesignToolchain { DesignToolchain(content: content) }

    private var pair: ContrastResult? {
        guard let foreground = content.swatches.first(where: { $0.token == foregroundToken }),
              let background = content.swatches.first(where: { $0.token == backgroundToken }) else {
            return nil
        }
        return ContrastResult(foreground: foreground, background: background)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading("Design Toolchain")
            stage("Design authoring") {
                Text("Choose a colour pair for your design. The button preview and contrast result update together.")
                    .font(.subheadline)
                swatchPicker("Text", selection: $foregroundToken)
                swatchPicker("Surface", selection: $backgroundToken)
                Button {
                    selection = .typography
                } label: {
                    Label("Open type specimens", systemImage: "textformat")
                }
            }

            stage("Coded components") {
                if let pair {
                    Button {
                        previewPressed = true
                    } label: {
                        Text(previewPressed ? "Button activated" : "Sample button")
                    }
                    .buttonStyle(StudioComponentButtonStyle(
                        foreground: pair.foreground.colour,
                        background: pair.background.colour
                    ))
                    .disabled(previewDisabled)
                }
                Toggle("Preview disabled state", isOn: $previewDisabled)
                    .tint(StudioTheme.canvas)
            }

            stage("Visual checks") {
                Text("WCAG AA normal text requires a contrast ratio of at least 4.5:1.")
                    .font(.subheadline)
                if let pair {
                    contrastLabel(pair)
                }
                DisclosureGroup("Recommended colour pairs") {
                    let results = toolchain.recommendedPairs
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(results, id: \.background.id) { result in
                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(result.foreground.name) on \(result.background.name)")
                                    .font(.subheadline)
                                contrastLabel(result)
                            }
                        }
                    }
                    .padding(.top, 12)
                }
            }

            stage("Token synchronization") {
                Text("Export the studio’s colour and typography tokens as JSON for tools that support the Design Tokens Community Group format.")
                    .font(.subheadline)
                Button {
                    prepareExport()
                } label: {
                    Label("Export design tokens", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.bordered)
            }

            stage("Living documentation") {
                NavigationLink {
                    StudioWebPage()
                } label: {
                    Label("Open the Studio webpage", systemImage: "globe")
                }
                Button {
                    selection = .blog
                } label: {
                    Label("Read studio articles", systemImage: "book")
                }
            }
        }
        .fileExporter(
            isPresented: $exporting,
            document: exportDocument,
            contentType: .json,
            defaultFilename: "ha-design-tokens"
        ) { result in
            if case .failure(let error) = result {
                exportError = error.localizedDescription
            }
        }
        .alert("Couldn’t export design tokens", isPresented: Binding(
            get: { exportError != nil },
            set: { if !$0 { exportError = nil } }
        )) {
            Button("OK", role: .cancel) { exportError = nil }
        } message: {
            Text(exportError ?? "")
        }
    }

    private func stage<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title)
            content()
        }
        .paperCard()
        .tint(StudioTheme.canvas)
        .environment(\.colorScheme, .light)
    }

    private func swatchPicker(_ title: String, selection: Binding<String>) -> some View {
        Picker(title, selection: selection) {
            ForEach(content.swatches) { swatch in
                Text(swatch.name).tag(swatch.id)
            }
        }
    }

    private func contrastLabel(_ result: ContrastResult) -> some View {
        let ratio = result.ratio.formatted(.number.precision(.fractionLength(2)))
        return Label(
            "\(ratio):1 · \(result.passes ? "Pass" : "Below AA")",
            systemImage: result.passes ? "checkmark.circle" : "exclamationmark.circle"
        )
        .font(.subheadline.weight(.semibold))
        .monospacedDigit()
    }

    private func prepareExport() {
        do {
            exportDocument = TokenDocument(data: try toolchain.tokenData())
            exporting = true
        } catch {
            exportError = error.localizedDescription
        }
    }
}

private struct StudioComponentButtonStyle: ButtonStyle {
    let foreground: Color
    let background: Color
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .frame(minHeight: 44)
            .foregroundStyle(foreground)
            .background(background, in: RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(foreground.opacity(0.35))
            }
            .opacity(isEnabled && !configuration.isPressed ? 1 : 0.55)
    }
}

private struct TokenDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    let data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.data = data
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
