import SwiftUI

struct OnboardingView: View {
    @Binding var isOnboardingDone: Bool
    @State private var selectedEras: Set<MusicEra> = []
    @State private var username: String = ""

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Pet + welcome
            VStack(spacing: 12) {
                Text("🐶")
                    .font(.system(size: 80))
                Text("Hey! I'm your Pet DJ")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("Tell me what you like and I'll find your perfect songs.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            // Name input
            VStack(alignment: .leading, spacing: 8) {
                Text("What should I call you?")
                    .font(.headline)
                    .padding(.horizontal)

                TextField("Your name", text: $username)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
            }

            // Era picker
            VStack(alignment: .leading, spacing: 12) {
                Text("What era do you vibe with?")
                    .font(.headline)
                    .padding(.horizontal)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                    ForEach(MusicEra.allCases) { era in
                        Button(action: { toggleEra(era) }) {
                            VStack(spacing: 4) {
                                Text(era.emoji)
                                    .font(.title2)
                                Text(era.label)
                                    .font(.caption)
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(selectedEras.contains(era)
                                        ? Color.accentColor.opacity(0.2)
                                        : Color(.systemGray6))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(selectedEras.contains(era)
                                            ? Color.accentColor : .clear, lineWidth: 2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }

            Spacer()

            // Continue button
            Button(action: saveAndContinue) {
                Text("Let's go 🐾")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(selectedEras.isEmpty ? Color.gray : Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .padding(.horizontal)
            }
            .disabled(selectedEras.isEmpty)

            Spacer().frame(height: 8)
        }
    }

    private func toggleEra(_ era: MusicEra) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if selectedEras.contains(era) {
            selectedEras.remove(era)
        } else {
            selectedEras.insert(era)
        }
    }

    private func saveAndContinue() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        let eraStrings = selectedEras.map { $0.rawValue }
        UserDefaults.standard.set(eraStrings, forKey: "selectedEras")
        if !username.isEmpty {
            UserDefaults.standard.set(username, forKey: "username")
        }
        isOnboardingDone = true
    }
}
