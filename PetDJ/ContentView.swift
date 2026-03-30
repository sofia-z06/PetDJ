import SwiftUI

struct ContentView: View {
    @State private var viewModel = PetDJViewModel()

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                // Gradient background
                LinearGradient(
                    colors: viewModel.selectedMood?.gradientColors ?? [Color(.systemBackground)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.6), value: viewModel.selectedMood)

                VStack(spacing: 0) {
                    // Header section (non-scrolling)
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

                    // Scrollable content section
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

                // Sticky now playing bar
                VStack {
                    Spacer()
                    NowPlayingBar(songs: viewModel.allSongs)
                        .padding(.bottom, 8)
                }
            }
            .navigationTitle("Pet DJ 🎧")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
