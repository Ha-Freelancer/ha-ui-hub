#if os(iOS) && canImport(SwiftUI)
import SwiftUI
import Testing
import UIKit
import HaUIHub

@MainActor
struct GlassComponentsTests {
    private struct Example: View {
        @State private var name = ""

        var body: some View {
            VStack(spacing: HaTokens.Spacing.lg) {
                HaGlassCard {
                    Text("Ha UI Hub").haTypography(.heading3)
                }
                HaGlassTextField("Name", text: $name, placeholder: "Your name")
                HaGlassGroup {
                    HStack {
                        HaGlassButton("Save", systemImage: "checkmark") {}
                        HaGlassButton("Cancel", kind: .secondary) {}
                    }
                }
                HaGlassButton("Saving", isLoading: true) {}
                HaGlassButton("Disabled") {}.disabled(true)
            }
            .padding()
        }
    }

    // A smoke check for view construction and hosting, not an interaction/snapshot test.
    @Test(arguments: [false, true])
    func hostsGlassComponents(darkAppearance: Bool) {
        let root = Example()
            .environment(\.colorScheme, darkAppearance ? .dark : .light)
            .environment(\.dynamicTypeSize, darkAppearance ? .accessibility2 : .large)
        let controller = UIHostingController(rootView: root)
        controller.loadViewIfNeeded()
        controller.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
        controller.view.layoutIfNeeded()
        #expect(controller.isViewLoaded)
    }
}
#endif
