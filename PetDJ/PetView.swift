import SwiftUI

struct PetView: View {
    let message: String
    let mood: Mood?
    @State private var isAnimating = false
    @State private var isBouncing = false

    var petEmoji: String {
        switch mood {
        case .happy:    return "🐶"
        case .sad:      return "🐾"
        case .chill:    return "😎"
        case .focus:    return "🦊"
        case .energy:   return "🐺"
        case .surprise: return "🐱"
        case nil:       return "🐶"
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            Text(petEmoji)
                .font(.system(size: 80))
                .scaleEffect(isBouncing ? 1.2 : (isAnimating ? 1.05 : 1.0))
                .animation(
                    isBouncing
                        ? .spring(response: 0.3, dampingFraction: 0.4).repeatCount(3)
                        : .easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                    value: isBouncing ? isBouncing : isAnimating
                )
                .onAppear { isAnimating = true }
                .onChange(of: mood) {
                    isBouncing = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        isBouncing = false
                    }
                }
        }
    }
}
