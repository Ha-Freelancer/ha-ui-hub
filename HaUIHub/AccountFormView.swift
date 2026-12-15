import SwiftUI
import UIKit

struct AccountFormView: View {
    @State private var mode: AccountFormMode
    @State private var input = AccountFormInput()
    @State private var errors: [AccountField: String] = [:]
    @State private var completed = false
    @FocusState private var focusedField: AccountField?
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var typeSize

    private let buttonBlue = Color(studioHex: "#0610FC")
    private let errorColour = Color(studioHex: "#A12637")

    init(mode: AccountFormMode) {
        _mode = State(initialValue: mode)
    }

    var body: some View {
        StudioPage {
            HStack(alignment: .center, spacing: 24) {
                if sizeClass == .regular && !typeSize.isAccessibilitySize {
                    accountArtwork.frame(maxWidth: 270)
                }
                form.frame(maxWidth: 490)
            }
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(mode.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(StudioTheme.canvas, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tint(StudioTheme.paper)
    }

    private var accountArtwork: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25)
                .fill(StudioTheme.night)
            Circle()
                .strokeBorder(StudioTheme.periwinkle.opacity(0.5), lineWidth: 1)
                .frame(width: 142, height: 142)
            Circle()
                .strokeBorder(StudioTheme.periwinkle.opacity(0.5), lineWidth: 1)
                .frame(width: 107, height: 107)
            Image(systemName: mode == .signUp ? "person.crop.circle.badge.plus" : "lock")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(StudioTheme.paper)
        }
        .frame(minHeight: 260)
        .accessibilityHidden(true)
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(mode.rawValue)
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Text("Use sample details for this form preview.")
                    .font(.subheadline)
                    .foregroundStyle(StudioTheme.section)
            }

            ForEach(mode.fields, id: \.self) { field in
                VStack(alignment: .leading, spacing: 6) {
                    Text(field.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .accessibilityHidden(true)

                    fieldInput(field)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 10)
                        .frame(minHeight: 48)
                        .background(.white, in: RoundedRectangle(cornerRadius: 10))
                        .overlay {
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(
                                    errors[field] != nil ? errorColour :
                                        (focusedField == field ? buttonBlue : StudioTheme.section.opacity(0.33)),
                                    lineWidth: focusedField == field ? 2 : 1
                                )
                                .allowsHitTesting(false)
                        }
                        .accessibilityLabel(field.rawValue)
                        .accessibilityHint(errors[field] ?? "")

                    if let message = errors[field] {
                        Label(message, systemImage: "exclamationmark.circle")
                            .font(.footnote)
                            .foregroundStyle(errorColour)
                    }
                }
            }

            Button(action: submit) {
                Text(mode.rawValue)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(buttonBlue, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)

            if completed {
                Label("Form validated.", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(studioHex: "#176343"))
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { alternateActionLabel; alternateAction }
                    .fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading, spacing: 5) { alternateActionLabel; alternateAction }
            }
            NavigationLink {
                StudioWebPage(resource: mode.resource, title: "\(mode.rawValue) webpage")
            } label: {
                Label("Open webpage", systemImage: "globe")
                    .font(.subheadline)
            }
        }
        .paperCard()
        .tint(buttonBlue)
        .environment(\.colorScheme, .light)
    }

    private var alternateActionLabel: some View {
        Text(mode == .signUp ? "Already have an account?" : "New to Ha Ui Hub?")
            .font(.subheadline)
    }

    private var alternateAction: some View {
        Button(mode.other.rawValue) {
            focusedField = nil
            mode = mode.other
            input = AccountFormInput()
            errors = [:]
            completed = false
        }
        .font(.subheadline.weight(.semibold))
    }

    @ViewBuilder private func fieldInput(_ field: AccountField) -> some View {
        switch field {
        case .name:
            TextField(field.placeholder, text: $input.name)
                .textContentType(.name)
                .textInputAutocapitalization(.words)
                .submitLabel(.next)
                .focused($focusedField, equals: field)
                .onSubmit { focusedField = .email }
                .onChange(of: input.name) { clearFeedback(for: field) }
        case .email:
            TextField(field.placeholder, text: $input.email)
                .textContentType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.emailAddress)
                .submitLabel(.next)
                .focused($focusedField, equals: field)
                .onSubmit { focusedField = .password }
                .onChange(of: input.email) { clearFeedback(for: field) }
        case .password:
            SecureField(field.placeholder, text: $input.password)
                .textContentType(mode == .signUp ? .newPassword : .password)
                .submitLabel(.go)
                .focused($focusedField, equals: field)
                .onSubmit(submit)
                .onChange(of: input.password) { clearFeedback(for: field) }
        }
    }

    private func clearFeedback(for field: AccountField) {
        errors.removeValue(forKey: field)
        completed = false
    }

    private func submit() {
        errors = input.errors(for: mode)
        focusedField = mode.fields.first { errors[$0] != nil }
        completed = errors.isEmpty
        if completed {
            UIAccessibility.post(notification: .announcement, argument: "Form validated.")
        }
    }
}
