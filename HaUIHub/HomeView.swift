import SwiftUI

struct HomeView: View {
    let content: StudioContent
    @Binding var selection: HubTab
    @Environment(\.dynamicTypeSize) private var dynamicType
    @ScaledMetric(relativeTo: .largeTitle) private var heroSize: CGFloat = 54

    private var columns: [GridItem] {
        [GridItem(dynamicType.isAccessibilitySize ? .flexible() : .adaptive(minimum: 150), spacing: 12, alignment: .top)]
    }

    var body: some View {
        StudioPage {
            brand
            hero
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(AccountFormMode.allCases, id: \.self) { mode in
                    NavigationLink {
                        AccountFormView(mode: mode)
                    } label: {
                        Label(mode.rawValue, systemImage: mode == .signUp ? "person.badge.plus" : "lock")
                            .font(.headline)
                            .paperCard()
                    }
                    .buttonStyle(.plain)
                }
            }

            NavigationLink {
                PricingView()
            } label: {
                Label("Plans", systemImage: "creditcard")
                    .font(.headline)
                    .paperCard()
            }
            .buttonStyle(.plain)

            NavigationLink {
                ComponentsLibraryView()
            } label: {
                Label("Components Library", systemImage: "square.grid.2x2")
                    .font(.headline)
                    .paperCard()
            }
            .buttonStyle(.plain)

            NavigationLink {
                IconLibraryView()
            } label: {
                Label("Icons & Emoji", systemImage: "face.smiling")
                    .font(.headline)
                    .paperCard()
            }
            .buttonStyle(.plain)

            NavigationLink {
                PatternLibraryView()
            } label: {
                Label("Design Patterns", systemImage: "rectangle.3.group")
                    .font(.headline)
                    .paperCard()
            }
            .buttonStyle(.plain)

            DesignToolchainView(content: content, selection: $selection)

            VStack(alignment: .leading, spacing: 12) {
                SectionHeading("Explore the system")
                LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                    ForEach([HubTab.typography, .shadows, .colours, .blog], id: \.self) { tab in
                        Button {
                            selection = tab
                        } label: {
                            TopicTile(tab: tab)
                        }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .combine)
                    }
                }
            }

            let featured = content.posts.filter { $0.featured == true }
            if !featured.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading("Featured reading")
                    ForEach(featured) { post in
                        NavigationLink(value: post) {
                            PostRow(post: post)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var brand: some View {
        HStack(spacing: 11) {
            Text("HA")
                .font(.system(.headline, design: .monospaced, weight: .semibold))
                .padding(9)
                .background(StudioTheme.paper, in: RoundedRectangle(cornerRadius: 9))
                .foregroundStyle(StudioTheme.ink)
                .accessibilityHidden(true)
            Text("Ha Ui Hub")
                .font(.headline)
            Spacer(minLength: 0)
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("Ha Freelance Design System Studio")
                .font(.caption.weight(.semibold))
                .textCase(.uppercase)
                .tracking(1.2)
                .foregroundStyle(StudioTheme.mist)

            Text("Type, colour, and shadow.")
                .font(.system(size: heroSize, weight: .light))
                .tracking(-heroSize * 0.03)
                .accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)

            Text("A shared reference for the decisions that keep a product consistent as it grows.")
                .font(.body)
                .foregroundStyle(StudioTheme.mist)
                .frame(maxWidth: 440, alignment: .leading)

            Button {
                selection = .typography
            } label: {
                Label("Explore typography", systemImage: "arrow.right")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(StudioTheme.paper, in: Capsule())
                    .foregroundStyle(StudioTheme.ink)
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: 28)
                .fill(LinearGradient(
                    colors: [StudioTheme.night, StudioTheme.section],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .overlay(alignment: .bottomTrailing) {
                    StudioMotif()
                        .frame(width: 170, height: 170)
                        .padding(.trailing, 18)
                        .padding(.bottom, 15)
                        .opacity(0.23)
                }
        }
    }
}

private struct StudioMotif: View {
    var body: some View {
        ZStack {
            ForEach([56.0, 98, 140, 168], id: \.self) { diameter in
                Circle()
                    .strokeBorder(StudioTheme.periwinkle.opacity(0.75), lineWidth: 1)
                    .frame(width: diameter, height: diameter)
            }
            Rectangle()
                .fill(StudioTheme.periwinkle.opacity(0.75))
                .frame(width: 170, height: 1)
            Rectangle()
                .fill(StudioTheme.periwinkle.opacity(0.75))
                .frame(width: 1, height: 170)
            Circle()
                .fill(StudioTheme.brass)
                .frame(width: 11, height: 11)
                .offset(x: 49)
        }
        .accessibilityHidden(true)
    }
}

private struct TopicTile: View {
    let tab: HubTab

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                Image(systemName: tab.icon)
                    .font(.title3)
                    .frame(width: 44, height: 44)
                    .background(StudioTheme.mist, in: RoundedRectangle(cornerRadius: 12))
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right")
                    .font(.caption.weight(.semibold))
            }
            .accessibilityHidden(true)

            Text(tab.rawValue)
                .font(.headline)
            Text(tab.summary)
                .font(.subheadline)
                .foregroundStyle(StudioTheme.ink.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
        }
        .paperCard()
    }
}
