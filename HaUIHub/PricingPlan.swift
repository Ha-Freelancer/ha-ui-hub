import Foundation

enum PricingPlan: String, CaseIterable, Identifiable {
    case trial
    case pro
    case max

    var id: String { rawValue }

    var name: String {
        switch self {
        case .trial: "Free Trial"
        case .pro: "Pro"
        case .max: "Max"
        }
    }

    var priceInPence: Int {
        switch self {
        case .trial: 0
        case .pro: 10_089
        case .max: 400_088
        }
    }

    var price: String {
        (Decimal(priceInPence) / 100).formatted(.currency(code: "GBP").locale(Locale(identifier: "en_GB")))
    }

    var inclusions: [String] {
        switch self {
        case .trial: ["Downloadable HTML file", "Responsive card example"]
        case .pro: ["HTML with Tailwind utilities", "Tailwind CSS source and compiled stylesheet", "JavaScript for the Tailwind example"]
        case .max: ["All design files", "SwiftUI project and website", "Design tokens and both starter bundles"]
        }
    }

    var downloads: [PlanDownload] {
        switch self {
        case .trial:
            [PlanDownload(label: "Download HTML file", filename: "ha-ui-hub-trial.html"),
             PlanDownload(label: "Download Free Trial ZIP", filename: "ha-ui-hub-free-trial.zip")]
        case .pro:
            [PlanDownload(label: "Download Pro sample files", filename: "ha-ui-hub-pro-tailwind.zip")]
        case .max:
            [PlanDownload(label: "Download Max design files", filename: "ha-ui-hub-max-design.zip")]
        }
    }
}

struct PlanDownload: Identifiable {
    let label: String
    let filename: String

    var id: String { filename }

    var url: URL? {
        Bundle.main.url(
            forResource: filename,
            withExtension: nil,
            subdirectory: "StudioWeb/downloads"
        )
    }
}
