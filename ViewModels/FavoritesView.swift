import SwiftUI

struct FavoritesView: View {
    @State private var favorites: [Song] = []
    @State private var audioManager = AudioPlayerManager.shared

    var body: some View {
        NavigationView {
            Group {
                if favorites.isEmpty {
                    VStack(spacing: 16) {
                        Text("🤍")
                            .font(.system(size: 60))
                        Text("No favorites yet!")
                            .font(.headline)
                        Text("Tap the heart on any song to save it.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                } else {
                    List {
                        ForEach(favorites) { song in
                            HStack(spacing: 12) {
                                AsyncImage(url: song.artworkURL) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.gray.opacity(0.3))
                                }
                                .frame(width: 48, height: 48)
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

                                if song.previewURL != nil {
                                    Button(action: { audioManager.play(song: song) }) {
                                        Image(systemName: audioManager.currentlyPlayingID == song.id && audioManager.isPlaying
                                              ? "pause.fill" : "play.fill")
                                            .foregroundColor(.accentColor)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 4)
                            .swipeActions {
                                Button(role: .destructive) {
                                    _ = UserDefaultsManager.toggleFavorite(song)
                                    favorites = UserDefaultsManager.getFavoriteSongs()
                                } label: {
                                    Label("Remove", systemImage: "heart.slash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Favorites ❤️")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { favorites = UserDefaultsManager.getFavoriteSongs() }
        }
    }
}
