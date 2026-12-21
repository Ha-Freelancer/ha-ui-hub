#if os(iOS) && canImport(SwiftUI)
import SwiftUI
import UIKit

/// A reusable glass surface for compact, floating controls and cards.
private struct HaGlassSurface: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if reduceTransparency {
            content
                .background(Color(uiColor: .secondarySystemBackground), in: shape)
                .overlay {
                    shape.strokeBorder(.primary.opacity(0.15), lineWidth: 1)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
        } else {
            content.glassEffect(.regular, in: shape)
        }
    }
}

public extension View {
    /// Applies native Liquid Glass after layout, or an opaque accessibility fallback.
    func haGlassSurface(cornerRadius: CGFloat = HaTokens.Radius.card) -> some View {
        modifier(HaGlassSurface(cornerRadius: cornerRadius))
    }
}

public struct HaGlassCard<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding(HaTokens.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .haGlassSurface()
    }
}

public enum HaGlassButtonKind: Sendable {
    case primary
    case secondary
}

/// A native button with a consistent touch target and a caller-controlled loading state.
public struct HaGlassButton: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.isEnabled) private var isEnabled

    private let title: String
    private let systemImage: String?
    private let kind: HaGlassButtonKind
    private let isLoading: Bool
    private let action: @MainActor () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        kind: HaGlassButtonKind = .primary,
        isLoading: Bool = false,
        action: @escaping @MainActor () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.kind = kind
        self.isLoading = isLoading
        self.action = action
    }

    private var button: some View {
        Button {
            guard HaButtonState(isEnabled: isEnabled, isLoading: isLoading).allowsActivation else { return }
            action()
        } label: {
            HStack(spacing: HaTokens.Spacing.sm) {
                if isLoading {
                    ProgressView().controlSize(.small).accessibilityHidden(true)
                } else if let systemImage {
                    Image(systemName: systemImage).accessibilityHidden(true)
                }
                Text(title)
                    .haTypography(.button)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, HaTokens.Spacing.lg)
            .padding(.vertical, HaTokens.Spacing.sm)
            .frame(minWidth: HaTokens.Control.minimumTouchTarget,
                   minHeight: HaTokens.Control.standardHeight)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(Text(title))
        .accessibilityValue(isLoading ? Text("Loading") : Text(""))
        .disabled(isLoading)
    }

    public var body: some View {
        Group {
            switch (kind, reduceTransparency) {
            case (.primary, false):
                button.buttonStyle(.glassProminent).tint(HaTokens.Palette.primaryAction.color)
            case (.secondary, false):
                button.buttonStyle(.glass)
            case (.primary, true):
                button.buttonStyle(.borderedProminent).tint(HaTokens.Palette.primaryAction.color)
            case (.secondary, true):
                button.buttonStyle(.bordered)
            }
        }
        .buttonBorderShape(.roundedRectangle(radius: HaTokens.Radius.control))
    }
}

/// A labelled, binding-backed text field with a focus indicator.
public struct HaGlassTextField: View {
    @Binding private var text: String
    @FocusState private var isFocused: Bool

    private let title: String
    private let placeholder: String

    public init(_ title: String, text: Binding<String>, placeholder: String = "") {
        self.title = title
        self._text = text
        self.placeholder = placeholder
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: HaTokens.Spacing.sm) {
            Text(title)
                .haTypography(.label)
                .accessibilityHidden(true)
            TextField(title, text: $text, prompt: Text(placeholder))
                .textFieldStyle(.plain)
                .haTypography(.body)
                .accessibilityLabel(Text(title))
                .focused($isFocused)
                .padding(.horizontal, HaTokens.Spacing.md)
                .padding(.vertical, HaTokens.Spacing.sm)
                .frame(minHeight: HaTokens.Control.standardHeight)
                .haGlassSurface(cornerRadius: HaTokens.Radius.control)
                .overlay {
                    if isFocused {
                        RoundedRectangle(cornerRadius: HaTokens.Radius.control, style: .continuous)
                            .strokeBorder(.primary, lineWidth: HaTokens.Control.focusStroke)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
        }
    }
}

/// Combines nearby floating glass controls using SwiftUI's native container.
public struct HaGlassGroup<Content: View>: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    private let spacing: CGFloat
    private let content: Content

    public init(spacing: CGFloat = HaTokens.Spacing.sm,
                @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        if reduceTransparency {
            content
        } else {
            GlassEffectContainer(spacing: spacing) {
                content
            }
        }
    }
}
#endif
