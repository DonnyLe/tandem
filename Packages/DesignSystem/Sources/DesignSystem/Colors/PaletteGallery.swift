import SwiftUI

/// Every `Palette` color on one screen. This is the check for the package: compare the light and
/// dark previews against the Foundations page in Figma.
///
/// Uses literal spacing and system fonts because the spacing and type tokens don't exist yet (#5).
struct PaletteGallery: View {
    private struct Swatch: Identifiable {
        let name: String
        let color: Color
        var id: String { name }
    }

    private let groups: [(title: String, swatches: [Swatch])] = [
        ("Partners", [
            Swatch(name: "me", color: Palette.me),
            Swatch(name: "meSubtle", color: Palette.meSubtle),
            Swatch(name: "partner", color: Palette.partner),
            Swatch(name: "partnerSubtle", color: Palette.partnerSubtle),
        ]),
        ("Backgrounds and surfaces", [
            Swatch(name: "backgroundPrimary", color: Palette.backgroundPrimary),
            Swatch(name: "backgroundSecondary", color: Palette.backgroundSecondary),
            Swatch(name: "surfaceCard", color: Palette.surfaceCard),
            Swatch(name: "border", color: Palette.border),
        ]),
        ("Text", [
            Swatch(name: "textPrimary", color: Palette.textPrimary),
            Swatch(name: "textSecondary", color: Palette.textSecondary),
            Swatch(name: "textTertiary", color: Palette.textTertiary),
            Swatch(name: "textOnAccent", color: Palette.textOnAccent),
        ]),
        ("Accent", [
            Swatch(name: "accent", color: Palette.accent),
            Swatch(name: "accentSubtle", color: Palette.accentSubtle),
        ]),
        ("Status", [
            Swatch(name: "statusSuccess", color: Palette.statusSuccess),
            Swatch(name: "statusWarning", color: Palette.statusWarning),
            Swatch(name: "statusDanger", color: Palette.statusDanger),
        ]),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                ForEach(groups, id: \.title) { group in
                    section(group.title, swatches: group.swatches)
                }
            }
            .padding(24)
        }
        .background(Palette.backgroundPrimary)
    }

    private func section(_ title: String, swatches: [Swatch]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Palette.textPrimary)
            ForEach(swatches) { swatch in
                HStack(spacing: 12) {
                    Circle()
                        .fill(swatch.color)
                        .overlay(Circle().stroke(Palette.border, lineWidth: 1))
                        .frame(width: 36, height: 36)
                    Text(swatch.name)
                        .font(.subheadline.monospaced())
                        .foregroundStyle(Palette.textSecondary)
                }
            }
        }
    }
}

#Preview("Light") {
    PaletteGallery()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    PaletteGallery()
        .preferredColorScheme(.dark)
}
