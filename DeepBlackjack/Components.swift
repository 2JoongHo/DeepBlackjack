import SwiftUI

struct CardView: View {
    let card: Card?
    var isHidden: Bool = false
    var backSkin: CardBackSkin = .classicNavy

    var body: some View {
        ZStack {
            if isHidden || card == nil {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: backSkin.gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 72, height: 104)
                    .shadow(color: backSkin == .gold24k ? .yellow.opacity(0.45) : .black.opacity(0.35), radius: 6, x: 0, y: 3)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(backSkin.borderColor, lineWidth: backSkin == .gold24k ? 2.5 : 1.5)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(backSkin.borderColor.opacity(0.5), lineWidth: 1)
                            .padding(6)
                    )

                Image(systemName: backSkin.emblemIcon)
                    .font(.title2.bold())
                    .foregroundStyle(backSkin == .gold24k ? Color.black.opacity(0.6) : backSkin.borderColor.opacity(0.85))
            } else if let card = card {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .frame(width: 72, height: 104)
                    .shadow(color: .black.opacity(0.35), radius: 5, x: 0, y: 3)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1.5)
                    )

                VStack {
                    HStack {
                        Text(card.rank.label)
                            .font(.headline.bold())
                            .foregroundStyle(card.suit.color)
                        Spacer()
                    }
                    Spacer()
                    Text(card.suit.rawValue)
                        .font(.system(size: 32))
                        .foregroundStyle(card.suit.color)
                    Spacer()
                    HStack {
                        Spacer()
                        Text(card.rank.label)
                            .font(.headline.bold())
                            .foregroundStyle(card.suit.color)
                    }
                }
                .padding(8)
                .frame(width: 72, height: 104)
            }
        }
    }
}

struct BigActionButton: View {
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(color.gradient)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: color.opacity(0.4), radius: 6, x: 0, y: 3)
        }
    }
}

// MARK: - 타격/피해 시 화면 흔들림 (Shake) 효과
struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 10
    var shakesPerUnit: CGFloat = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = amount * sin(animatableData * .pi * shakesPerUnit)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}
