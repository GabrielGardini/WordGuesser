import SwiftUI

struct AnimatedCardButtonStyle: ButtonStyle {
    // Bruto-like constants
    private let backgroundColor: Color = .brandButton // #240B99
    private let accentColor: Color = .white
    private let shadowOpacity: CGFloat = 1
    private let strokeWidth: CGFloat = 2
    private let cornerRadius: CGFloat = 5
    private let offset: CGFloat = 4

    func makeBody(configuration: Configuration) -> some View {
        ZStack {
            // Shadow layer (offset)
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(accentColor.opacity(shadowOpacity))
                .offset(x: offset, y: offset)

            // Face + stroke + label
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(accentColor, lineWidth: strokeWidth)
                )
                .overlay(
                    configuration.label
                        .foregroundStyle(accentColor)
                        .padding(.horizontal)
                )
                .offset(x: 0, y: 0)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 12)
        .contentShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}
