import SwiftUI

struct MoodEntry: Identifiable {
    let id = UUID()
    let mood: Mood
    let date: Date
}

struct MoodHistoryView: View {
    @State private var entries: [MoodEntry] = []

    private let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .full
        f.timeStyle = .none
        return f
    }()

    var groupedByDay: [(key: String, value: [MoodEntry])] {
        var groups: [String: [MoodEntry]] = [:]
        for entry in entries {
            let key = dayFormatter.string(from: entry.date)
            groups[key, default: []].append(entry)
        }
        return groups.map { (key: $0.key, value: $0.value) }
            .sorted { ($0.value.first?.date ?? .distantPast) > ($1.value.first?.date ?? .distantPast) }
    }

    var body: some View {
        NavigationView {
            Group {
                if entries.isEmpty {
                    VStack(spacing: 16) {
                        Text("🐾")
                            .font(.system(size: 60))
                        Text("No mood history yet!")
                            .font(.headline)
                        Text("Select a mood to start tracking.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                } else {
                    List {
                        ForEach(groupedByDay, id: \.key) { group in
                            Section(header: Text(group.key)) {
                                ForEach(group.value) { entry in
                                    HStack(spacing: 12) {
                                        Text(entry.mood.emoji)
                                            .font(.title2)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(entry.mood.rawValue.capitalized)
                                                .fontWeight(.medium)
                                            Text(entry.date, style: .time)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Mood History 📅")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { loadHistory() }
        }
    }

    private func loadHistory() {
        let formatter = ISO8601DateFormatter()
        entries = UserDefaultsManager.getMoodHistory()
            .compactMap { dict in
                guard let moodRaw = dict["mood"],
                      let dateStr = dict["date"],
                      let mood = Mood(rawValue: moodRaw),
                      let date = formatter.date(from: dateStr)
                else { return nil }
                return MoodEntry(mood: mood, date: date)
            }
            .sorted { $0.date > $1.date }
    }
}