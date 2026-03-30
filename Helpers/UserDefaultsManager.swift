import Foundation

struct UserDefaultsManager {
    private static let favoriteGenreKey = "favoriteGenre"
    private static let lastMoodKey = "lastMood"

    static func saveFavoriteGenre(_ genre: String) {
        UserDefaults.standard.set(genre, forKey: favoriteGenreKey)
    }

    static func getFavoriteGenre() -> String? {
        UserDefaults.standard.string(forKey: favoriteGenreKey)
    }

    static func saveLastMood(_ mood: Mood) {
        UserDefaults.standard.set(mood.rawValue, forKey: lastMoodKey)
    }

    static func getLastMood() -> Mood? {
        guard let raw = UserDefaults.standard.string(forKey: lastMoodKey) else { return nil }
        return Mood(rawValue: raw)
    }
}
