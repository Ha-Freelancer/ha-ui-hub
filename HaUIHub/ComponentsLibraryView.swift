import SwiftUI

struct ComponentsLibraryView: View {
    var body: some View {
        StudioPage {
            StudioHeader(
                title: "Components Library",
                description: "Try the studio’s buttons, fields, navigation, feedback, and messaging components."
            )

            ComponentButtons()
            ComponentInputs()
            ComponentNavigation()
            ComponentFeedback()
            ComponentChat()

            NavigationLink {
                IconLibraryView()
            } label: {
                Label("Browse icons and emoji", systemImage: "face.smiling")
                    .font(.headline)
                    .paperCard()
            }
            .buttonStyle(.plain)

            NavigationLink {
                PatternLibraryView()
            } label: {
                Label("Browse design patterns", systemImage: "rectangle.3.group")
                    .font(.headline)
                    .paperCard()
            }
            .buttonStyle(.plain)

            NavigationLink {
                StudioWebPage(resource: "components", title: "Components webpage")
            } label: {
                Label("Open components webpage", systemImage: "globe")
                    .font(.headline)
                    .paperCard()
            }
            .buttonStyle(.plain)
        }
        .navigationTitle("Components")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(StudioTheme.canvas, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tint(StudioTheme.paper)
    }
}

private struct ComponentSection<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeading(title)
            content
        }
        .paperCard()
        .tint(StudioTheme.canvas)
        .environment(\.colorScheme, .light)
    }
}

private enum LibraryButtonStyle: String, CaseIterable, ButtonStyle {
    case primary = "Primary"
    case secondary = "Secondary"
    case outline = "Outline"
    case ghost = "Ghost"
    case destructive = "Destructive"
    case link = "Link"

    private var fill: Color {
        switch self {
        case .primary: StudioTheme.canvas
        case .secondary: StudioTheme.mist
        case .destructive: Color(studioHex: "#A12637")
        case .outline, .ghost, .link: .clear
        }
    }

    private var ink: Color {
        switch self {
        case .primary, .destructive: StudioTheme.paper
        case .secondary: StudioTheme.ink
        case .outline, .ghost, .link: StudioTheme.canvas
        }
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(ink)
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .frame(minWidth: 44, minHeight: 44)
            .background(fill, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(self == .outline ? StudioTheme.canvas : .clear)
            }
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.7 : 1)
            .modifier(LibraryEnabledOpacity())
    }
}

private struct LibraryEnabledOpacity: ViewModifier {
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        content.opacity(isEnabled ? 1 : 0.45)
    }
}

private struct ComponentButtons: View {
    @State private var feedback = ""
    @State private var selected = false
    @State private var isLoading = false
    @Environment(\.dynamicTypeSize) private var dynamicType

    private var columns: [GridItem] {
        [GridItem(dynamicType.isAccessibilitySize ? .flexible() : .adaptive(minimum: 126), spacing: 8, alignment: .leading)]
    }

    var body: some View {
        ComponentSection(title: "Buttons") {
            LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
                ForEach(LibraryButtonStyle.allCases, id: \.self) { style in
                    Button {
                        feedback = "\(style.rawValue) button selected."
                    } label: {
                        Text(style.rawValue).underline(style == .link)
                    }
                    .buttonStyle(style)
                }
                Button("Disabled") {}
                    .buttonStyle(LibraryButtonStyle.secondary)
                    .disabled(true)
                Button {
                    isLoading = true
                    feedback = "Loading example started."
                } label: {
                    if isLoading {
                        HStack {
                            ProgressView().controlSize(.small)
                            Text("Loading")
                        }
                    } else {
                        Text("Try loading")
                    }
                }
                .buttonStyle(LibraryButtonStyle.secondary)
                .disabled(isLoading)
                .task(id: isLoading) {
                    guard isLoading else { return }
                    try? await Task.sleep(for: .milliseconds(700))
                    guard !Task.isCancelled else { return }
                    feedback = "Loading example finished."
                    isLoading = false
                }
                Button {
                    feedback = "Icon button selected."
                } label: {
                    Image(systemName: "plus")
                }
                .buttonStyle(LibraryButtonStyle.outline)
                .accessibilityLabel("Add")
                Button {
                    feedback = "Download button selected."
                } label: {
                    Label("Download", systemImage: "arrow.down.to.line")
                }
                .buttonStyle(LibraryButtonStyle.secondary)
                Button {
                    selected.toggle()
                    feedback = selected ? "Favourite on." : "Favourite off."
                } label: {
                    Label("Favourite", systemImage: selected ? "heart.fill" : "heart")
                }
                .buttonStyle(selected ? LibraryButtonStyle.primary : .outline)
                .accessibilityValue(selected ? "On" : "Off")
            }
            if !feedback.isEmpty {
                Text(feedback).font(.subheadline)
            }
        }
    }
}

private struct ComponentInputs: View {
    @State private var name = ""
    @State private var email = "example"
    @State private var password = ""
    @State private var notifications = false
    @State private var accountFeedback = ""
    @Environment(\.dynamicTypeSize) private var dynamicType

    private var emailError: Bool {
        guard !email.isEmpty else { return false }
        let parts = email.split(separator: "@", omittingEmptySubsequences: false)
        return parts.count != 2 || parts[0].isEmpty || !parts[1].contains(".") || email.contains(where: \.isWhitespace)
    }

    var body: some View {
        let buttons = dynamicType.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 8))

        ComponentSection(title: "Text inputs and account buttons") {
            field("Full name") {
                TextField("Jane Doe", text: $name)
                    .textContentType(.name)
            }
            field("Email", invalid: emailError) {
                TextField("you@example.com", text: $email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .accessibilityHint(emailError ? "Enter a complete email address." : "")
            }
            if emailError {
                Label("Enter a complete email address.", systemImage: "exclamationmark.circle.fill")
                    .font(.footnote)
                    .foregroundStyle(Color(studioHex: "#A12637"))
            }
            field("Password") {
                SecureField("Demo password", text: $password)
            }
            field("Disabled field") {
                TextField("Unavailable", text: .constant(""))
                    .disabled(true)
            }
            Toggle("Notifications", isOn: $notifications)
            buttons {
                accountButton("Sign up", icon: "person.badge.plus", style: .primary)
                accountButton("Sign in", icon: "person", style: .secondary)
                accountButton("Log in", icon: "arrow.right.to.line", style: .outline)
            }
            if !accountFeedback.isEmpty {
                Text(accountFeedback).font(.subheadline)
            }
        }
    }

    private func field<Content: View>(
        _ title: String,
        invalid: Bool = false,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .accessibilityHidden(true)
            content()
                .accessibilityLabel(title)
                .padding(.horizontal, 12)
                .frame(minHeight: 46)
                .background(.white, in: RoundedRectangle(cornerRadius: 9))
                .overlay {
                    RoundedRectangle(cornerRadius: 9)
                        .strokeBorder(invalid ? Color(studioHex: "#A12637") : StudioTheme.section.opacity(0.32))
                        .allowsHitTesting(false)
                }
        }
    }

    private func accountButton(_ title: String, icon: String, style: LibraryButtonStyle) -> some View {
        Button {
            accountFeedback = "\(title) demo selected."
        } label: {
            Label(title, systemImage: icon)
        }
        .buttonStyle(style)
    }
}

private enum PreviewDestination: String, CaseIterable {
    case overview = "Overview"
    case activity = "Activity"
    case profile = "Profile"

    var icon: String {
        switch self {
        case .overview: "house"
        case .activity: "clock"
        case .profile: "person.crop.circle"
        }
    }
}

private struct ComponentNavigation: View {
    @State private var destination = PreviewDestination.overview
    @State private var sort = "Recent"
    @State private var showSidebar = true
    @Environment(\.dynamicTypeSize) private var dynamicType

    var body: some View {
        let layout = dynamicType.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 10))

        ComponentSection(title: "Navigation") {
            Text("Top navigation bar").font(.headline)
            HStack {
                Button {
                    showSidebar.toggle()
                } label: {
                    Image(systemName: "sidebar.left")
                }
                .buttonStyle(LibraryButtonStyle.ghost)
                .accessibilityLabel(showSidebar ? "Hide sidebar" : "Show sidebar")
                Text("Demo workspace").font(.subheadline.weight(.semibold))
                Spacer(minLength: 0)
                Menu {
                    ForEach(PreviewDestination.allCases, id: \.self) { item in
                        Button { destination = item } label: {
                            Label(item.rawValue, systemImage: item.icon)
                        }
                    }
                } label: {
                    Label("Navigation menu", systemImage: "line.3.horizontal")
                        .labelStyle(.iconOnly)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel("Navigation menu")
            }
            .padding(.horizontal, 4)
            .background(StudioTheme.mist, in: RoundedRectangle(cornerRadius: 10))

            layout {
                if showSidebar {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Sidebar").font(.headline)
                        ForEach(PreviewDestination.allCases, id: \.self) { item in
                            routeButton(item, bottom: false)
                        }
                    }
                }

                Text("Showing \(destination.rawValue)")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(.white, in: RoundedRectangle(cornerRadius: 10))
            }

            Text("Bottom navigation bar").font(.headline)
            let bottom = dynamicType.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                : AnyLayout(HStackLayout(alignment: .center, spacing: 2))
            bottom {
                ForEach(PreviewDestination.allCases, id: \.self) { item in
                    routeButton(item, bottom: true)
                }
            }
            .padding(5)
            .background(StudioTheme.mist, in: RoundedRectangle(cornerRadius: 10))

            Picker("Drop-down menu", selection: $sort) {
                Text("Recent").tag("Recent")
                Text("Name").tag("Name")
                Text("Popular").tag("Popular")
            }
            .pickerStyle(.menu)
        }
    }

    private func routeButton(_ item: PreviewDestination, bottom: Bool) -> some View {
        Button {
            destination = item
        } label: {
            Label(item.rawValue, systemImage: item.icon)
                .font(.caption.weight(.semibold))
                .frame(maxWidth: bottom ? .infinity : nil)
        }
        .buttonStyle(destination == item ? LibraryButtonStyle.primary : .ghost)
        .accessibilityAddTraits(destination == item ? .isSelected : [])
    }
}

private struct ComponentFeedback: View {
    var body: some View {
        ComponentSection(title: "Status cards and icons") {
            feedback("Success", detail: "Your changes were saved.", icon: "checkmark.circle.fill", color: "#176343")
            feedback("Error", detail: "Something went wrong. Try again.", icon: "xmark.circle.fill", color: "#A12637")
            feedback("Warning", detail: "Review these details before continuing.", icon: "exclamationmark.triangle.fill", color: "#775000")
            feedback("Unsuccessful", detail: "The payment did not go through.", icon: "minus.circle.fill", color: "#A12637")
            feedback("Invalid", detail: "This value does not match the required format.", icon: "exclamationmark.octagon.fill", color: "#A12637")
            feedback("Information", detail: "Changes are saved on this device.", icon: "info.circle.fill", color: "#3B35AF")
            feedback("Bank card", detail: "Card payment", icon: "creditcard.fill", color: "#3B35AF")
            feedback("ATM", detail: "Cash withdrawal", icon: "banknote.fill", color: "#3B35AF")
        }
    }

    private func feedback(_ title: String, detail: String, icon: String, color: String) -> some View {
        let accent = Color(studioHex: color)
        return HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(accent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail).font(.footnote)
            }
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
    }
}

private struct ComponentChat: View {
    @State private var draft = ""
    @State private var messages: [String] = []

    private var message: String { draft.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ComponentSection(title: "Chat box") {
            Text("Messages appear in this demo.")
                .font(.subheadline)
            Text("Hello! Try sending a message.")
                .padding(10)
                .background(StudioTheme.mist, in: RoundedRectangle(cornerRadius: 10))

            ForEach(messages.indices, id: \.self) { index in
                Text(messages[index])
                    .padding(10)
                    .foregroundStyle(StudioTheme.paper)
                    .background(StudioTheme.canvas, in: RoundedRectangle(cornerRadius: 10))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }

            TextField("Write a message", text: $draft)
                .submitLabel(.send)
                .onSubmit(send)
                .padding(12)
                .background(.white, in: RoundedRectangle(cornerRadius: 9))
                .overlay {
                    RoundedRectangle(cornerRadius: 9)
                        .strokeBorder(StudioTheme.section.opacity(0.32))
                        .allowsHitTesting(false)
                }
            Button(action: send) {
                Label("Send message", systemImage: "paperplane.fill")
            }
            .buttonStyle(LibraryButtonStyle.primary)
            .disabled(message.isEmpty)
        }
    }

    private func send() {
        guard !message.isEmpty else { return }
        messages.append(message)
        draft = ""
    }
}
