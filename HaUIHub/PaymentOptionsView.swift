import SwiftUI
import UIKit

struct PaymentOptionsView: View {
    let plan: PricingPlan?
    @State private var method = PaymentMethod.card
    @State private var values: [PaymentField: String] = [:]
    @State private var errors: [PaymentField: String] = [:]
    @State private var showsCode = false
    @State private var completed = false
    @FocusState private var focusedField: PaymentField?
    @Environment(\.dynamicTypeSize) private var typeSize

    private let buttonBlue = Color(studioHex: "#0610FC")
    private let errorColour = Color(studioHex: "#A12637")

    var body: some View {
        VStack(alignment: .leading, spacing: 17) {
            SectionHeading("Payment options")
            if let plan {
                Text("\(plan.name) · \(plan.price)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(StudioTheme.section)
            }
            Text("You can pay with")
                .font(.headline)
            LazyVGrid(columns: [GridItem(typeSize.isAccessibilitySize ? .flexible() : .adaptive(minimum: 135), spacing: 8)], spacing: 8) {
                ForEach(PaymentMethod.allCases) { option in
                    methodButton(option)
                }
            }

            Divider()
            Text("Use sample details. Payment information stays in this demo.")
                .font(.footnote)
                .foregroundStyle(StudioTheme.section)

            if method.fields.isEmpty {
                Text("Preview the \(method.rawValue) selection.")
                    .font(.subheadline)
            } else {
                Text(method == .card ? "Card details" : "Bank details")
                    .font(.headline)
                ForEach(method.fields, id: \.self) { field in
                    inputRow(field)
                }
            }

            Button(action: submit) {
                Text("Continue with \(method.rawValue)")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(12)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(buttonBlue, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)

            if completed {
                Label("Payment preview complete. No payment was taken.", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(studioHex: "#176343"))
            }
        }
        .paperCard()
        .environment(\.colorScheme, .light)
        .tint(buttonBlue)
        .onChange(of: plan) { clearForm() }
        .onDisappear { clearForm() }
    }

    private func methodButton(_ option: PaymentMethod) -> some View {
        Button {
            guard method != option else { return }
            method = option
            clearForm()
        } label: {
            Label(option.rawValue, systemImage: option.icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(method == option ? buttonBlue : StudioTheme.ink)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.horizontal, 10)
                .background(method == option ? StudioTheme.mist : StudioTheme.paper, in: RoundedRectangle(cornerRadius: 10))
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(method == option ? buttonBlue : StudioTheme.section.opacity(0.25))
                        .allowsHitTesting(false)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(method == option ? .isSelected : [])
    }

    private func inputRow(_ field: PaymentField) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(field.rawValue)
                .font(.subheadline.weight(.semibold))
                .accessibilityHidden(true)
            HStack(spacing: 7) {
                let value = binding(for: field)
                Group {
                    if field == .securityCode && !showsCode {
                        SecureField(field.placeholder, text: value)
                    } else {
                        TextField(field.placeholder, text: value)
                    }
                }
                .keyboardType(field == .fullName ? .default : .numberPad)
                .textInputAutocapitalization(field == .fullName ? .words : .never)
                .autocorrectionDisabled()
                .focused($focusedField, equals: field)
                .accessibilityLabel(field.rawValue)
                .accessibilityHint(errors[field] ?? "")
                if field == .securityCode {
                    Button {
                        showsCode.toggle()
                    } label: {
                        Image(systemName: showsCode ? "eye.slash" : "eye")
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(showsCode ? "Hide CVV" : "Show CVV")
                }
            }
            .padding(.horizontal, 11)
            .frame(minHeight: 48)
            .background(.white, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(errors[field] == nil ? StudioTheme.section.opacity(0.3) : errorColour)
                    .allowsHitTesting(false)
            }
            if let error = errors[field] {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(errorColour)
            }
        }
    }

    private func binding(for field: PaymentField) -> Binding<String> {
        Binding(
            get: { values[field] ?? "" },
            set: { value in
                values[field] = value
                errors.removeValue(forKey: field)
                completed = false
            }
        )
    }

    private func clearForm() {
        focusedField = nil
        values = [:]
        errors = [:]
        showsCode = false
        completed = false
    }

    private func submit() {
        errors = [:]
        for field in method.fields {
            errors[field] = field.error(for: values[field] ?? "")
        }
        if let firstError = method.fields.first(where: { errors[$0] != nil }) {
            focusedField = firstError
        } else {
            clearForm()
            completed = true
            UIAccessibility.post(notification: .announcement, argument: "Payment preview complete. No payment was taken.")
        }
    }
}
