import Foundation
import AVFoundation
import Observation

@Observable
class AudioPlayerManager {
    static let shared = AudioPlayerManager()
    private var player: AVPlayer?
    
    var currentlyPlayingID: String? = nil
    var isPlaying: Bool = false
    
    func play(song: Song) {
        guard let url = song.previewURL else { return }
        
        // If tapping the same song, toggle play/pause
        if currentlyPlayingID == song.id {
            togglePlayPause()
            return
        }
        
        // Stop any currently playing song first
        stop()
        
        // Now play the new song
        player = AVPlayer(url: url)
        player?.play()
        currentlyPlayingID = song.id
        isPlaying = true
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
