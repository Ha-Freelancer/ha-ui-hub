import Foundation

enum PaymentMethod: String, CaseIterable, Identifiable {
    case applePay = "Apple Pay"
    case googlePay = "Google Pay"
    case paypal = "PayPal"
    case onlineBanking = "Online banking"
    case card = "Bank card"

    var id: Self { self }

    var icon: String {
        switch self {
        case .applePay: "apple.logo"
        case .googlePay: "g.circle"
        case .paypal: "p.circle"
        case .onlineBanking: "building.columns"
        case .card: "creditcard"
        }
    }

    var fields: [PaymentField] {
        switch self {
        case .card: [.fullName, .cardNumber, .securityCode]
        case .onlineBanking: [.fullName, .accountNumber, .sortCode]
        case .applePay, .googlePay, .paypal: []
        }
    }
}

enum PaymentField: String, Hashable {
    case fullName = "Full name"
    case cardNumber = "Bank card number"
    case accountNumber = "Account number"
    case sortCode = "Sort code"
    case securityCode = "CVV"

    var placeholder: String {
        switch self {
        case .fullName: "Enter your full name"
        case .cardNumber: "Enter your bank card number"
        case .accountNumber: "Enter your account number"
        case .sortCode: "Enter your sort code"
        case .securityCode: "Enter CVV"
        }
    }

    func error(for value: String) -> String? {
        let text = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { return placeholder + "." }
        if self == .fullName { return nil }

        let digits = self == .securityCode ? text : text.filter { $0 != " " && $0 != "-" }
        let isNumeric = digits.utf8.allSatisfy { (48...57).contains($0) }
        switch self {
        case .fullName: return nil
        case .cardNumber:
            return isNumeric && (12...19).contains(digits.count) ? nil : "Enter a sample card number with 12 to 19 digits."
        case .accountNumber:
            return isNumeric && digits.count == 8 ? nil : "Enter an 8-digit sample account number."
        case .sortCode:
            return isNumeric && digits.count == 6 ? nil : "Enter a 6-digit sample sort code."
        case .securityCode:
            return isNumeric && (3...4).contains(digits.count) ? nil : "Enter a 3- or 4-digit sample CVV."
        }
    }
}
