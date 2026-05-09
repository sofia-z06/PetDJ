import Foundation
import AVFoundation
import Observation

@Observable
class AudioPlayerManager {
    static let shared = AudioPlayerManager()
    private var player: AVPlayer?

    var currentlyPlayingID: String? = nil
    var isPlaying: Bool = false
    var sessionMoodLogged = false

    func play(song: Song) {
        guard let url = song.previewURL else { return }

        if currentlyPlayingID == song.id {
            togglePlayPause()
            return
        }

        stop()

        player = AVPlayer(url: url)
        player?.play()
        currentlyPlayingID = song.id
        isPlaying = true

        if let genre = UserDefaultsManager.getFavoriteGenre() {
            UserDefaultsManager.incrementPlayCount(for: genre)
        }
        if !sessionMoodLogged, let mood = UserDefaultsManager.getLastMood() {
            UserDefaultsManager.saveMoodEntry(mood)
            sessionMoodLogged = true
            }
    }

    func togglePlayPause() {
        guard let player = player else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    func stop() {
        player?.pause()
        player = nil
        currentlyPlayingID = nil
        isPlaying = false
    }
}
