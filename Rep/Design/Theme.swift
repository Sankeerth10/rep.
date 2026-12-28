import SwiftUI

enum RepTheme {
    // Afterhours — adaptive neutral surfaces with a high-contrast lime accent.
    static let lime = Color(red: 0.851, green: 1.0, blue: 0.475) // #D9FF79
    static let charcoal = Color(red: 0.090, green: 0.098, blue: 0.118) // #17191E
    static let ink = Color(red: 0.125, green: 0.133, blue: 0.157) // #202228
    static let offWhite = Color(red: 0.965, green: 0.965, blue: 0.945) // #F6F6F1
    static let mutedLime = Color(red: 0.478, green: 0.604, blue: 0.235) // #7A9A3C

    static func background(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? charcoal : offWhite
    }
    static func surface(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.16, green: 0.173, blue: 0.20) : .white
    }
    static func foreground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? .white : ink
    }
    static func secondary(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.69, green: 0.70, blue: 0.73) : Color(red: 0.45, green: 0.47, blue: 0.49)
    }
    static func accent(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? lime : mutedLime
    }
}

struct RepCard<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    @ViewBuilder let content: Content
    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RepTheme.surface(scheme), in: RoundedRectangle(cornerRadius: 22))
    }
}

struct RepPrimaryButton: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
        }
        .buttonStyle(.plain)
        .foregroundStyle(scheme == .dark ? RepTheme.charcoal : RepTheme.lime)
        .background(scheme == .dark ? RepTheme.lime : RepTheme.ink, in: RoundedRectangle(cornerRadius: 15))
    }
}
