import Foundation

struct StudioContent: Decodable {
    let posts: [Post]
    let swatches: [Swatch]
    let typeRoles: [TypeRole]
    let weights: [TypeWeight]
    let shadowRules: [ShadowRule]
    let shadowTokens: ShadowTokens

    static let bundled = try? load()

    static func load() throws -> Self {
        guard let url = Bundle.main.url(forResource: "StudioContent", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode(Self.self, from: Data(contentsOf: url))
    }
}

enum ArticleCategory: String, CaseIterable, Decodable, Hashable, Identifiable {
    case foundations = "Foundations"
    case craft = "Craft"
    case practice = "Practice"

    var id: Self { self }
}

struct Post: Decodable, Identifiable, Hashable {
    let slug: String
    let title: String
    let excerpt: String
    let category: ArticleCategory
    let tags: [String]
    let date: String?
    let read: String
    let featured: Bool?
    let cover: String?
    let author: String?
    let blocks: [PostBlock]

    var id: String { slug }

    func matches(_ query: String) -> Bool {
        let searchText = [title, excerpt, category.rawValue, author ?? ""] + tags + blocks.flatMap(\.searchTerms)
        return query.isEmpty || searchText.contains { $0.localizedStandardContains(query) }
    }
}

enum PostBlock: Decodable, Hashable {
    struct Item: Decodable, Hashable {
        let title: String
        let text: String
    }

    private enum Kind: String, Decodable { case p, h2, note, benefits, steps, quote, code, link }
    private enum CodingKeys: CodingKey { case kind, text, items, url }
    case paragraph(String), heading(String), note(String), benefits([Item]), steps([Item])
    case quote(String), code(String), link(String, URL)

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        switch try container.decode(Kind.self, forKey: .kind) {
        case .p: self = .paragraph(try container.decode(String.self, forKey: .text))
        case .h2: self = .heading(try container.decode(String.self, forKey: .text))
        case .note: self = .note(try container.decode(String.self, forKey: .text))
        case .benefits: self = .benefits(try container.decode([Item].self, forKey: .items))
        case .steps: self = .steps(try container.decode([Item].self, forKey: .items))
        case .quote: self = .quote(try container.decode(String.self, forKey: .text))
        case .code: self = .code(try container.decode(String.self, forKey: .text))
        case .link:
            self = .link(try container.decode(String.self, forKey: .text), try container.decode(URL.self, forKey: .url))
        }
    }

    var searchTerms: [String] {
        switch self {
        case .paragraph(let text), .heading(let text), .note(let text),
             .quote(let text), .code(let text), .link(let text, _): [text]
        case .benefits(let items), .steps(let items): items.flatMap { [$0.title, $0.text] }
        }
    }
}

enum SwatchGroup: String, CaseIterable, Decodable, Hashable, Identifiable {
    case primary = "Primary"
    case secondary = "Secondary"
    case accent = "Accent"

    var id: Self { self }
}

struct Swatch: Decodable, Identifiable {
    let name: String
    let hex: String
    let token: String
    let group: SwatchGroup
    let usage: String
    let on: String

    var id: String { token }
}

struct TypeRole: Decodable, Identifiable {
    let role: String
    let weight: String
    let px: String
    let rem: String
    let line: String
    let tracking: String
    let sample: String
    let cssWeight: Int

    var id: String { role }
    var size: CGFloat { CGFloat(Double(px) ?? 16) }
    var letterSpacing: CGFloat {
        CGFloat(Double(tracking.replacingOccurrences(of: "em", with: "")) ?? 0) * size
    }
}

struct TypeWeight: Decodable, Identifiable {
    let label: String
    let value: Int

    var id: Int { value }
}

struct ShadowRule: Decodable, Identifiable {
    let rule: String
    let spec: String

    var id: String { rule }
}

struct ShadowTokens: Decodable {
    let rest: String
    let lift: String
}
