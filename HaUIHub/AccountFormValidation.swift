import Foundation

enum AccountFormMode: String, CaseIterable, Hashable {
    case signUp = "Sign up"
    case signIn = "Sign in"

    var other: Self { self == .signUp ? .signIn : .signUp }
    var resource: String { self == .signUp ? "signup" : "signin" }
    var fields: [AccountField] { self == .signUp ? [.name, .email, .password] : [.email, .password] }
}

enum AccountField: String, Hashable {
    case name = "Full name"
    case email = "Email address"
    case password = "Password"

    var placeholder: String { "Enter your " + rawValue.lowercased() }
}

struct AccountFormInput {
    var name = ""
    var email = ""
    var password = ""

    func errors(for mode: AccountFormMode) -> [AccountField: String] {
        var messages: [AccountField: String] = [:]
        if mode == .signUp && name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            messages[.name] = "Enter your full name."
        }
        let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if address.isEmpty {
            messages[.email] = "Enter your email address."
        } else if address.range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#, options: .regularExpression) == nil {
            messages[.email] = "Enter a complete email address."
        }
        if password.isEmpty {
            messages[.password] = "Enter your password."
        }
        return messages
    }
}
