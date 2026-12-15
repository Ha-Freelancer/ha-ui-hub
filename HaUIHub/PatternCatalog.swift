import Foundation

struct PatternCatalog: Decodable, Sendable {
    let topics: [Topic]
    let cards: [Card]
    let profiles: [Profile]
    let devices: [Device]
    let breakpoints: [Breakpoint]
    let spacing: [Int]

    static let bundled: Self? = {
        guard let url = Bundle.main.url(forResource: "catalog", withExtension: "json", subdirectory: "StudioWeb/pattern-assets"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Self.self, from: data)
    }()

    func breakpoint(for width: Int) -> Breakpoint? {
        breakpoints.last { $0.minimum <= width }
    }

    struct Topic: Decodable, Identifiable, Sendable {
        let id: String
        let title: String
        let detail: String
        let icon: String
    }

    struct Card: Decodable, Identifiable, Sendable {
        let id: String
        let title: String
        let detail: String
        let tone: String
        let icon: String
        let action: String?
        let value: String?
    }

    struct Profile: Decodable, Identifiable, Sendable {
        let id: String
        let name: String
        let company: String
        let role: String
        let style: String
    }

    struct Device: Decodable, Identifiable, Sendable {
        let name: String
        let family: String
        let width: Int
        let height: Int

        var id: String { name }
    }

    struct Breakpoint: Decodable, Identifiable, Sendable {
        let name: String
        let minimum: Int
        let columns: Int
        let margin: Int

        var id: Int { minimum }
    }
}
