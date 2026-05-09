import Foundation

struct UserDefaultsManager {
    private static let favoriteGenreKey = "favoriteGenre"
    private static let lastMoodKey = "lastMood"
    private static let moodHistoryKey = "moodHistory"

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

    static func incrementPlayCount(for genre: String) {
        let key = "playCount_\(genre)"
        let current = UserDefaults.standard.integer(forKey: key)
        UserDefaults.standard.set(current + 1, forKey: key)
    }

    static func getMostPlayedGenre() -> String? {
        let genres = ["Pop", "Ballads", "Lo-Fi", "Instrumental", "Workout", "Mixed"]
        let counts = genres.map { genre in
            (genre, UserDefaults.standard.integer(forKey: "playCount_\(genre)"))
        }
        guard let best = counts.max(by: { $0.1 < $1.1 }), best.1 > 0 else { return nil }
        return best.0
    }

    static func saveMoodEntry(_ mood: Mood) {
        var history = getMoodHistory()
        let entry: [String: String] = [
            "mood": mood.rawValue,
            "date": ISO8601DateFormatter().string(from: Date())
        ]
        history.append(entry)
        if history.count > 50 { history = Array(history.suffix(50)) }
        if let data = try? JSONSerialization.data(withJSONObject: history) {
            UserDefaults.standard.set(data, forKey: moodHistoryKey)
        }
    }

    static func getMoodHistory() -> [[String: String]] {
        guard let data = UserDefaults.standard.data(forKey: moodHistoryKey),
              let history = try? JSONSerialization.jsonObject(with: data) as? [[String: String]]
        else { return [] }
        return history
    }
    
    static func toggleFavorite(_ song: Song) -> Bool {
        var favorites = getFavoriteSongs()
        if let index = favorites.firstIndex(where: { $0.id == song.id }) {
            favorites.remove(at: index)
            saveFavorites(favorites)
            return false
        } else {
            favorites.append(song)
            saveFavorites(favorites)
            return true
        }
    }

    static func isFavorite(songID: String) -> Bool {
        getFavoriteSongs().contains(where: { $0.id == songID })
    }

    static func getFavoriteSongs() -> [Song] {
        guard let data = UserDefaults.standard.data(forKey: "favoriteSongs"),
              let songs = try? JSONDecoder().decode([Song].self, from: data)
        else { return [] }
        return songs
    }

    private static func saveFavorites(_ songs: [Song]) {
        if let data = try? JSONEncoder().encode(songs) {
            UserDefaults.standard.set(data, forKey: "favoriteSongs")
        }
    }
}
