import SwiftUI

struct ContentView: View {
    @State private var viewModel = PetDJViewModel()
    @State private var showHistory = false
    @State private var showFavorites = false
    @AppStorage("isOnboardingDone") private var isOnboardingDone = true

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                LinearGradient(
                    colors: viewModel.selectedMood?.gradientColors ?? [Color(.systemBackground)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.6), value: viewModel.selectedMood)

                VStack(spacing: 0) {
                    VStack(spacing: 20) {
                        PetView(
                            message: viewModel.petMessage,
                            mood: viewModel.selectedMood
                        )
                        .padding(.top, 20)

                        MoodSelectorView(
                            selectedMood: viewModel.selectedMood,
                            onSelect: { viewModel.selectMood($0) }
                        )

                        Divider()
                    }

                    if viewModel.isLoading {
                        VStack {
                            ProgressView("Finding your vibe...")
                                .padding()
                            Spacer()
                        }
                    } else if let error = viewModel.errorMessage {
                        VStack {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                                .padding()
                            Spacer()
                        }
                    } else {
                        SongListView(songs: viewModel.songs)
                            .environment(viewModel)
                    }
                }

                VStack {
                    Spacer()
                    NowPlayingBar(songs: viewModel.allSongs)
                        .padding(.bottom, 8)
                }
            }
            .navigationTitle("Pet DJ 🎧")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Reset") {
                        isOnboardingDone = false
                        UserDefaults.standard.removeObject(forKey: "moodHistory")
                        UserDefaults.standard.removeObject(forKey: "selectedEras")
                        UserDefaults.standard.removeObject(forKey: "username")
                        UserDefaults.standard.removeObject(forKey: "favoriteSongs")
                        for genre in ["Pop", "Ballads", "Lo-Fi", "Instrumental", "Workout", "Mixed"] {
                                UserDefaults.standard.removeObject(forKey: "playCount_\(genre)")
                            }
                    }
                    .font(.caption)
                    .foregroundColor(.red)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack {
                        Button(action: { showFavorites = true }) {
                            Image(systemName: "heart.fill")
                                .foregroundColor(.red)
                        }
                        Button(action: { showHistory = true }) {
                            Image(systemName: "clock.arrow.circlepath")
                        }
                    }
                }
            }
            .sheet(isPresented: $showHistory) {
                MoodHistoryView()
            }
            .sheet(isPresented: $showFavorites) {
                FavoritesView()
            }
        }
    }
}