import Foundation

struct PetPersonalityService {
    static func message(for mood: Mood, favGenre: String?) -> String {
        let name = UserDefaults.standard.string(forKey: "username")
        let namePrefix = name != nil ? "\(name!), " : ""

        let base: String
        switch mood {
        case .happy:    base = "\(namePrefix)you're glowing today! 😄"
        case .sad:      base = "I see you \(namePrefix)🥺 Let me sit with you."
        case .chill:    base = "Ahh \(namePrefix)the good life 😌"
        case .focus:    base = "Shhh \(namePrefix)🧠 Focus mode on."
        case .energy:   base = "LET'S GOOO \(namePrefix)⚡️"
        case .surprise: base = "Even I don't know \(namePrefix)🎲"
        }

        let mostPlayed = UserDefaultsManager.getMostPlayedGenre()
        if let mostPlayed = mostPlayed, mostPlayed != favGenre {
            return base + "\n(You've been on a \(mostPlayed) kick lately 🎵)"
        } else if let genre = favGenre {
            return base + "\n(I know you love \(genre) 🎵)"
        }
        return base
    }

    static func genre(for mood: Mood) -> String {
        switch mood {
        case .happy:    return "Pop"
        case .sad:      return "Ballads"
        case .chill:    return "Lo-Fi"
        case .focus:    return "Instrumental"
        case .energy:   return "Workout"
        case .surprise: return "Mixed"
        }
    }
}