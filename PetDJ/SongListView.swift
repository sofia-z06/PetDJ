import SwiftUI
import AVFoundation

struct SongListView: View {
    @Environment(PetDJViewModel.self) var viewModel
    let songs: [Song]
    @State private var audioManager = AudioPlayerManager.shared
    @State private var progress: [String: Double] = [:]
    @State private var timer: Timer?
    @State private var favoritedIDs: Set<String> = []

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(songs) { song in
                    HStack(spacing: 12) {
                        AsyncImage(url: song.artworkURL) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.3))
                        }
                        .frame(width: 52, height: 52)
                        .cornerRadius(8)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(song.title)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .lineLimit(1)
                            Text(song.artist)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }

                        Spacer()

                        Button(action: {
                            let isFav = UserDefaultsManager.toggleFavorite(song)
                            if isFav {
                                favoritedIDs.insert(song.id)
                            } else {
                                favoritedIDs.remove(song.id)
                            }
                        }) {
                            Image(systemName: favoritedIDs.contains(song.id) ? "heart.fill" : "heart")
                                .foregroundColor(favoritedIDs.contains(song.id) ? .red : .gray)
                                .font(.system(size: 16))
                        }
                        .buttonStyle(.plain)

                        if song.previewURL != nil {
                            Button(action: { audioManager.play(song: song) }) {
                                ZStack {
                                    Circle()
                                        .stroke(Color.accentColor.opacity(0.2), lineWidth: 2.5)
                                        .frame(width: 36, height: 36)

                                    Circle()
                                        .trim(from: 0, to: audioManager.currentlyPlayingID == song.id
                                              ? progress[song.id] ?? 0 : 0)
                                        .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                                        .frame(width: 36, height: 36)
                                        .rotationEffect(.degrees(-90))
                                        .animation(.linear(duration: 0.5), value: progress[song.id])

                                    Image(systemName: (audioManager.currentlyPlayingID == song.id && audioManager.isPlaying)
                                          ? "pause.fill" : "play.fill")
                                        .font(.system(size: 14))
                                        .foregroundColor(audioManager.currentlyPlayingID == song.id
                                                         ? .accentColor : .gray)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 4)

                    if song.id == songs.last?.id && !viewModel.isLoadingMore {
                        Color.clear
                            .frame(height: 0)
                            .onAppear {
                                Task { await viewModel.loadMoreSongs() }
                            }
                    }
                }

                if viewModel.isLoadingMore {
                    ProgressView()
                        .padding()
                }
            }
            .padding(.bottom, 90)
        }
        .onAppear {
            favoritedIDs = Set(UserDefaultsManager.getFavoriteSongs().map { $0.id })
        }
        .onChange(of: audioManager.currentlyPlayingID) {
            startProgressTracking()
        }
    }

    private func startProgressTracking() {
        timer?.invalidate()
        guard let id = audioManager.currentlyPlayingID, audioManager.isPlaying else { return }

        let totalDuration: Double = 30.0
        let startTime = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            let elapsed = Date().timeIntervalSince(startTime)
            let p = min(elapsed / totalDuration, 1.0)
            progress[id] = p
            if p >= 1.0 { timer?.invalidate() }
        }
    }
}