import SwiftUI

/// Every `Palette` color on one screen, to compare against the Foundations page in Figma.
/// Uses literal spacing and system fonts until those tokens exist.
struct PaletteGallery: View {
    private let swatches: [(name: String, color: Color)] = [
        ("offWhite", Palette.offWhite),
        ("cream", Palette.cream),
        ("sand", Palette.sand),
        ("stone", Palette.stone),
        ("warmGray", Palette.warmGray),
        ("charcoal", Palette.charcoal),
        ("rose", Palette.rose),
        ("lightRose", Palette.lightRose),
        ("sage", Palette.sage),
        ("lightSage", Palette.lightSage),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Palette")
                    .font(.title2.bold())
                    .foregroundStyle(Palette.charcoal)
                    .padding(.bottom, 8)
                ForEach(swatches, id: \.name) { swatch in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(swatch.color)
                            .overlay(Circle().stroke(Palette.stone, lineWidth: 1))
                            .frame(width: 36, height: 36)
                        Text(swatch.name)
                            .font(.subheadline.monospaced())
                            .foregroundStyle(Palette.warmGray)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .background(Palette.cream)
    }
}

#Preview {
    PaletteGallery()
}
