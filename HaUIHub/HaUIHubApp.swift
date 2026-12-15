import SwiftUI

@main
struct HaUIHubApp: App {
    private let content = StudioContent.bundled

    var body: some Scene {
        WindowGroup {
            if let content {
                HubTabs(content: content)
            } else {
                ContentUnavailableView(
                    "Studio content unavailable",
                    systemImage: "doc.questionmark",
                    description: Text("The bundled studio data could not be loaded.")
                )
            }
        }
    }
}

enum HubTab: String, Hashable {
    case home = "Home"
    case typography = "Typography"
    case shadows = "Shadows"
    case colours = "Colours"
    case blog = "Blog"

    var icon: String {
        switch self {
        case .home: "house"
        case .typography: "textformat.size"
        case .shadows: "square.3.layers.3d"
        case .colours: "swatchpalette"
        case .blog: "book"
        }
    }

    var summary: String {
        switch self {
        case .home: "The design system studio"
        case .typography: "The type scale and five weights"
        case .shadows: "Two layers for subtle depth"
        case .colours: "Indigo, paper, and brass"
        case .blog: "Essays on design systems"
        }
    }
}

struct HubTabs: View {
    let content: StudioContent
    @State private var selection = HubTab.home
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack {
                HomeView(content: content, selection: $selection)
                    .toolbar(.hidden, for: .navigationBar)
                    .navigationDestination(for: Post.self) { ArticleView(post: $0) }
            }
            .tabItem { tabLabel(.home) }
            .tag(HubTab.home)

            NavigationStack {
                TypographyView(content: content)
                    .toolbar(.hidden, for: .navigationBar)
            }
            .tabItem { tabLabel(.typography) }
            .tag(HubTab.typography)

            ShadowsView(content: content)
                .tabItem { tabLabel(.shadows) }
                .tag(HubTab.shadows)

            ColoursView(swatches: content.swatches)
                .tabItem { tabLabel(.colours) }
                .tag(HubTab.colours)

            NavigationStack {
                BlogView(posts: content.posts)
                    .toolbar(.hidden, for: .navigationBar)
                    .navigationDestination(for: Post.self) { ArticleView(post: $0) }
            }
            .tabItem { tabLabel(.blog) }
            .tag(HubTab.blog)
        }
        .tint(colorScheme == .dark ? StudioTheme.periwinkle : StudioTheme.canvas)
    }

    private func tabLabel(_ tab: HubTab) -> some View {
        Label(tab.rawValue, systemImage: tab.icon)
    }
}
