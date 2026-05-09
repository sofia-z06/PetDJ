import Foundation
import UIKit
import Observation

@MainActor
@Observable
class PetDJViewModel {
    var songs: [Song] = []
    var allSongs: [Song] = []
    var petMessage: String = "Hey! 🐾 Pick a mood and I'll find your song!"
    var selectedMood: Mood? = nil
    var isLoading: Bool = false
    var isLoadingMore: Bool = false
    var errorMessage: String? = nil
    
    private var currentQuery: String = ""
    private var currentPage: Int = 0
    private let songsPerPage: Int = 10
    private var hasMoreSongs: Bool = true

    private let musicService = AppleMusicService()

    func selectMood(_ mood: Mood) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        selectedMood = mood
        songs = []
        currentPage = 0
        hasMoreSongs = true
        isLoading = true
        errorMessage = nil
        currentQuery = mood.searchQuery
        AudioPlayerManager.shared.sessionMoodLogged = false

        UserDefaultsManager.saveLastMood(mood)
        let genre = PetPersonalityService.genre(for: mood)
        UserDefaultsManager.saveFavoriteGenre(genre)

        let favGenre = UserDefaultsManager.getFavoriteGenre()
        petMessage = PetPersonalityService.message(for: mood, favGenre: favGenre)

        Task {
            await loadMoreSongs()
        }
    }

    func loadMoreSongs() async {
        guard let mood = selectedMood, hasMoreSongs, !isLoadingMore else { return }
        
        isLoadingMore = true
        errorMessage = nil

        do {
            let offset = currentPage * songsPerPage
            let fetched = try await musicService.search(
                query: currentQuery,
                limit: songsPerPage,
                offset: offset
            )
            
            if fetched.isEmpty {
                hasMoreSongs = false
            } else {
                songs.append(contentsOf: fetched)
                for song in fetched {
                    if !allSongs.contains(where: { $0.id == song.id }) {
                        allSongs.append(song)
                    }
                }
                currentPage += 1
            }
        } catch {
            errorMessage = "Couldn't fetch songs 😿 Check your connection."
        }
        
        isLoading = false
        isLoadingMore = false
    }