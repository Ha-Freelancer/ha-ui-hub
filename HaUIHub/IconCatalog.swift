import Foundation

enum IconSet: String, CaseIterable, Hashable {
    case interface = "Interface"
    case social = "Social"
    case emoji = "Emoji"
}

struct IconCatalog: Decodable, Sendable {
    let interface: [CatalogIcon]
    let social: [CatalogIcon]
    let emoji: [CatalogIcon]

    static let bundled: Self? = {
        guard let url = Bundle.main.url(forResource: "catalog", withExtension: "json", subdirectory: "StudioWeb/icon-assets"),
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        return try? JSONDecoder().decode(Self.self, from: data)
    }()

    subscript(set: IconSet) -> [CatalogIcon] {
        switch set {
        case .interface: interface
        case .social: social
        case .emoji: emoji
        }
    }

    func groups(in set: IconSet) -> [String] {
        var seen = Set<String>()
        return self[set].map(\.group).filter { seen.insert($0).inserted }
    }

    func filtered(in set: IconSet, group: String?, query: String) -> [CatalogIcon] {
        let search = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if group == nil && search.isEmpty { return self[set] }
        let words = search.split(whereSeparator: \.isWhitespace).map(String.init)
        return self[set].filter { icon in
            (group == nil || icon.group == group) && icon.matches(search, words: words)
        }
    }
}

struct CatalogIcon: Decodable, Identifiable, Sendable {
    struct Sprite: Decodable, Sendable {
        static let tileSize = 48

        let file: String
        let column: Int
        let row: Int
    }

    let id: String
    let name: String
    let group: String
    let glyph: String?
    let image: String?
    let sprite: Sprite?
    let aliases: [String]?

    var copyValue: String { glyph ?? name }

    fileprivate func matches(_ query: String, words: [String]) -> Bool {
        guard !words.isEmpty else { return true }
        if glyph?.contains(query) == true { return true }

        let terms = [name, name.replacingOccurrences(of: "-", with: " "), group] + (aliases ?? [])
        return words.allSatisfy { word in
            terms.contains { $0.localizedStandardContains(word) }
        }
    }
}
