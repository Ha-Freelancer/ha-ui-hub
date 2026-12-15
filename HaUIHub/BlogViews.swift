import SwiftUI
import UIKit

struct BlogView: View {
    let posts: [Post]
    @State private var query = ""
    @State private var category: ArticleCategory?

    private var filteredPosts: [Post] {
        let search = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return posts.filter { post in
            (category == nil || post.category == category) && post.matches(search)
        }
    }

    var body: some View {
        StudioPage {
            StudioHeader(title: "Blog", description: "Notes on building and maintaining a design system.")

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .accessibilityHidden(true)
                    TextField("Search articles", text: $query)
                        .submitLabel(.search)
                    if !query.isEmpty {
                        Button {
                            query = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .padding(8)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Clear search")
                    }
                }
                .padding(.horizontal, 14)
                .frame(minHeight: 48)
                .foregroundStyle(StudioTheme.ink)
                .tint(StudioTheme.canvas)
                .background(StudioTheme.paper, in: RoundedRectangle(cornerRadius: 12))
                .environment(\.colorScheme, .light)

                Menu {
                    Picker("Category", selection: $category) {
                        Text("All categories").tag(nil as ArticleCategory?)
                        ForEach(ArticleCategory.allCases) { item in
                            Text(item.rawValue).tag(Optional(item))
                        }
                    }
                } label: {
                    Label(category?.rawValue ?? "All categories", systemImage: "line.3.horizontal.decrease")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .foregroundStyle(StudioTheme.paper)
                        .background(StudioTheme.night, in: Capsule())
                }
            }

            if filteredPosts.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("No matching articles").font(.headline)
                    Text("Try a different search or category.").font(.subheadline)
                }
                .paperCard()
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(filteredPosts) { post in
                        NavigationLink(value: post) {
                            PostRow(post: post)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

struct PostRow: View {
    let post: Post
    @Environment(\.dynamicTypeSize) private var dynamicType

    var body: some View {
        let layout = dynamicType.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 14))

        layout {
            ArticleCover(cover: post.cover, cornerRadius: 8)
                .frame(width: dynamicType.isAccessibilitySize ? nil : 86)

            VStack(alignment: .leading, spacing: 6) {
                ArticleMetadata(post: post, showsByline: false)
                EditorialText(post.title, role: .cardTitle)
                EditorialText(post.excerpt, role: .body)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .paperCard()
        .accessibilityElement(children: .combine)
    }
}

struct ArticleView: View {
    let post: Post

    var body: some View {
        StudioPage {
            VStack(alignment: .leading, spacing: 16) {
                ArticleMetadata(post: post, showsByline: true)
                EditorialText(post.title, role: .title)
                    .accessibilityHeading(.h1)
                ArticleCover(cover: post.cover, cornerRadius: 16)
                ForEach(post.blocks.indices, id: \.self) { index in
                    blockView(post.blocks[index])
                }
            }
            .paperCard()
            .textSelection(.enabled)
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Article")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(StudioTheme.night, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tint(StudioTheme.paper)
    }

    @ViewBuilder
    private func blockView(_ block: PostBlock) -> some View {
        switch block {
        case .paragraph(let text):
            EditorialText(text, role: .body)
        case .heading(let text):
            EditorialText(text, role: .heading)
                .accessibilityHeading(.h2)
        case .note(let text):
            EditorialText(text, role: .body)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(StudioTheme.mist, in: RoundedRectangle(cornerRadius: 12))
        case .quote(let text):
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "quote.opening")
                    .accessibilityHidden(true)
                EditorialText(text, role: .cardTitle)
            }
            .foregroundStyle(StudioTheme.section)
        case .code(let text):
            ScrollView(.horizontal) {
                Text(verbatim: text)
                    .font(.system(.body, design: .monospaced))
                    .padding(14)
            }
            .foregroundStyle(StudioTheme.paper)
            .background(StudioTheme.night, in: RoundedRectangle(cornerRadius: 12))
        case .link(let text, let url):
            Link(destination: url) {
                EditorialText(text, role: .body, underlined: true)
                    .foregroundStyle(StudioTheme.canvas)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.plain)
        case .benefits(let items):
            articleItems(items, numbered: false)
        case .steps(let items):
            articleItems(items, numbered: true)
        }
    }

    private func articleItems(_ items: [PostBlock.Item], numbered: Bool) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(items.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 6) {
                    EditorialText(numbered ? "\(index + 1). \(items[index].title)" : items[index].title, role: .subheading)
                        .accessibilityHeading(.h3)
                    EditorialText(items[index].text, role: .body)
                }
            }
        }
    }
}

private struct ArticleMetadata: View {
    let post: Post
    let showsByline: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            EditorialText("\(post.category.rawValue) · \(post.read) read", role: .caption)
            if showsByline {
                if let author = post.author {
                    EditorialText("By \(author)", role: .caption)
                }
                if let date = post.date {
                    EditorialText(date, role: .caption)
                }
            }
        }
        .foregroundStyle(StudioTheme.section)
    }
}

private struct EditorialText: View {
    enum Role: String {
        case title = "Heading 1"
        case heading = "Heading 2"
        case subheading = "Heading 3"
        case cardTitle = "Heading 4"
        case body = "Body"
        case caption = "Caption"

        var textStyle: Font.TextStyle {
            switch self {
            case .title: .largeTitle
            case .heading: .title2
            case .subheading: .title3
            case .cardTitle: .headline
            case .body: .body
            case .caption: .caption
            }
        }
    }

    let text: String
    let role: Role
    let underlined: Bool
    @ScaledMetric private var scale: CGFloat

    init(_ text: String, role: Role, underlined: Bool = false) {
        self.text = text
        self.role = role
        self.underlined = underlined
        _scale = ScaledMetric(wrappedValue: 1, relativeTo: role.textStyle)
    }

    var body: some View {
        if let token = StudioContent.bundled?.typeRoles.first(where: { $0.role == role.rawValue }) {
            let size = token.size * scale
            let lineHeight = size * CGFloat(Double(token.line) ?? 1.5)
            Text(text)
                .underline(underlined)
                .font(.system(size: size, weight: token.fontWeight))
                .tracking(token.letterSpacing * scale)
                .lineSpacing(max(0, lineHeight - UIFont.systemFont(ofSize: size).lineHeight))
        } else {
            Text(text).underline(underlined).font(.system(role.textStyle))
        }
    }
}

private struct ArticleCover: View {
    let cover: String?
    let cornerRadius: CGFloat

    private var symbol: String {
        switch cover {
        case "system": "square.grid.2x2"
        case "tokens": "tag"
        case "shadow": "square.3.layers.3d"
        case "type": "textformat.size"
        case "colour": "swatchpalette"
        case "handoff": "arrow.left.arrow.right"
        default: "book.closed"
        }
    }

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(LinearGradient(colors: [StudioTheme.night, StudioTheme.canvas], startPoint: .topLeading, endPoint: .bottomTrailing))
            .aspectRatio(16.0 / 9.0, contentMode: .fit)
            .overlay {
                GeometryReader { proxy in
                    let size = proxy.size.height
                    ZStack {
                        Circle()
                            .strokeBorder(StudioTheme.mist.opacity(0.35), lineWidth: 1)
                            .frame(width: size * 0.76, height: size * 0.76)
                        Image(systemName: symbol)
                            .font(.system(size: size * 0.33, weight: .medium))
                            .foregroundStyle(StudioTheme.paper)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .accessibilityHidden(true)
    }
}
