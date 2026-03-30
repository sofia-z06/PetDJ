import SwiftUI

enum Mood: String, CaseIterable, Identifiable {
    case happy, sad, chill, focus, energy, surprise

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .happy:    return "😄"
        case .sad:      return "😢"
        case .chill:    return "😎"
        case .focus:    return "🧠"
        case .energy:   return "⚡️"
        case .surprise: return "🎲"
        }
    }

    var searchQuery: String {
        // Load saved eras from UserDefaults
        let savedEras = (UserDefaults.standard.array(forKey: "selectedEras") as? [String] ?? [])
            .compactMap { MusicEra(rawValue: $0) }
            .filter { $0 != .mixed }

        let eraSuffix = savedEras.isEmpty ? "" : savedEras.randomElement()!.searchSuffix

        let base: String
        switch self {
        case .happy:    base = "feel good pop hits"
        case .sad:      base = "sad emotional ballads"
        case .chill:    base = "lo-fi chill beats"
        case .focus:    base = "deep focus instrumental"
        case .energy:   base = "high energy workout"
        case .surprise: base = Self.allCases.filter { $0 != .surprise }.randomElement()!.searchQuery
        }

        return eraSuffix.isEmpty ? base : "\(base) \(eraSuffix)"
    }

    var gradientColors: [Color] {
        switch self {
        case .happy:    return [Color.yellow.opacity(0.6), Color.orange.opacity(0.4)]
        case .sad:      return [Color.blue.opacity(0.5), Color.purple.opacity(0.4)]
        case .chill:    return [Color.teal.opacity(0.4), Color.cyan.opacity(0.3)]
        case .focus:    return [Color.indigo.opacity(0.5), Color.blue.opacity(0.3)]
        case .energy:   return [Color.red.opacity(0.5), Color.orange.opacity(0.4)]
        case .surprise: return [Color.pink.opacity(0.4), Color.purple.opacity(0.4)]
        }
    }
}
