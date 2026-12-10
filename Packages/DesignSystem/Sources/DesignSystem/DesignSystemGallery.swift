import SwiftUI

/// Every token on one screen, to compare against the Foundations page in Figma.
/// Uses system fonts until type tokens exist.
struct DesignSystemGallery: View {
    private let colors: [(name: String, color: Color)] = [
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

    private let spacings: [(name: String, value: CGFloat)] = [
        ("xxs", Spacing.xxs), ("xs", Spacing.xs), ("sm", Spacing.sm), ("md", Spacing.md),
        ("lg", Spacing.lg), ("xl", Spacing.xl), ("xxl", Spacing.xxl),
    ]

    private let radii: [(name: String, value: CGFloat)] = [
        ("sm", Radius.sm), ("md", Radius.md), ("lg", Radius.lg), ("xl", Radius.xl),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xxl) {
                palette
                spacing
                radius
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.xl)
        }
        .background(Palette.cream)
    }

    private var palette: some View {
        section("Palette") {
            ForEach(colors, id: \.name) { item in
                HStack(spacing: Spacing.md) {
                    Circle()
                        .fill(item.color)
                        .overlay(Circle().stroke(Palette.stone, lineWidth: 1))
                        .frame(width: 36, height: 36)
                    label(item.name)
                }
            }
        }
    }

    private var spacing: some View {
        section("Spacing") {
            ForEach(spacings, id: \.name) { item in
                HStack(spacing: Spacing.md) {
                    label("\(item.name) · \(Int(item.value))")
                        .frame(width: 80, alignment: .leading)
                    Capsule()
                        .fill(Palette.rose)
                        .frame(width: item.value * 6, height: 12)
                }
            }
        }
    }

    private var radius: some View {
        section("Corner radius") {
            HStack(spacing: Spacing.lg) {
                ForEach(radii, id: \.name) { item in
                    VStack(spacing: Spacing.sm) {
                        RoundedRectangle(cornerRadius: item.value)
                            .fill(Palette.sage)
                            .frame(width: 64, height: 64)
                        label("\(item.name) · \(Int(item.value))")
                    }
                }
            }
        }
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(Palette.charcoal)
            content()
        }
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.monospaced())
            .foregroundStyle(Palette.warmGray)
    }
}

#Preview {
    DesignSystemGallery()
}
