import SwiftUI

struct MoodSelectorView: View {
    let selectedMood: Mood?
    let onSelect: (Mood) -> Void

    let columns = [GridItem(.adaptive(minimum: 70))]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(Mood.allCases) { mood in
                Button(action: { onSelect(mood) }) {
                    VStack(spacing: 4) {
                        Text(mood.emoji).font(.title)
                        Text(mood.rawValue.capitalized)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .padding(10)
                    .background(selectedMood == mood ? Color.accentColor.opacity(0.2) : Color(.systemGray6))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(selectedMood == mood ? Color.accentColor : .clear, lineWidth: 2)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    MoodSelectorView(selectedMood: nil) { _ in }
}
