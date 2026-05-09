import SwiftUI

struct PetView: View {
    let message: String
    let mood: Mood?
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
                .scaleEffect(isBouncing ? 1.2 : 1.0)
                .animation(
                    .spring(response: 0.3, dampingFraction: 0.4).repeatCount(3),
                    value: isBouncing
                )
                .onChange(of: mood) {
                    isBouncing = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        isBouncing = false
                    }
                }

            Text(message)
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
        }
    }
}