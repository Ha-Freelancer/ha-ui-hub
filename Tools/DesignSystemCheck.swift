import Foundation

@main
struct DesignSystemCheck {
    static func main() {
        let arguments = CommandLine.arguments
        guard arguments.count == 3 else {
            fail("Usage: design-system-check <studio-content.json> <design-tokens.json>")
        }

        let source = URL(fileURLWithPath: arguments[1])
        let destination = URL(fileURLWithPath: arguments[2])
        guard source.standardizedFileURL.resolvingSymlinksInPath() != destination.standardizedFileURL.resolvingSymlinksInPath() else {
            fail("Choose an export path different from the source file.")
        }

        do {
            try checkAndExport(from: source, to: destination)
        } catch {
            fail(error.localizedDescription)
        }
    }

    private static func checkAndExport(from source: URL, to destination: URL) throws {
        let content = try JSONDecoder().decode(StudioContent.self, from: Data(contentsOf: source))
        let toolchain = DesignToolchain(content: content)
        let checks = toolchain.recommendedPairs

        for result in checks {
            let ratio = result.ratio.formatted(.number.precision(.fractionLength(2)))
            print("\(result.passes ? "PASS" : "FAIL") \(result.foreground.name) on \(result.background.name) · \(ratio):1")
        }

        guard !checks.isEmpty, checks.count == content.swatches.count, checks.allSatisfy(\.passes) else {
            fail("Token export stopped. Every swatch needs a valid recommended pairing that meets 4.5:1.")
        }

        let tokens = try toolchain.tokenData()
        try tokens.write(to: destination, options: .atomic)
        print("Exported \(content.swatches.count) colour and \(content.typeRoles.count) typography tokens to \(destination.path).")
    }

    private static func fail(_ message: String) -> Never {
        FileHandle.standardError.write(Data((message + "\n").utf8))
        exit(EXIT_FAILURE)
    }
}
