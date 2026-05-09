# 🛠️ Technical Documentation | Pet DJ

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [State Management](#state-management)
3. [Data Layer](#data-layer)
4. [Music API Integration](#music-api-integration)
5. [Audio Playback](#audio-playback)
6. [Pagination](#pagination)
7. [Pet Personality System](#pet-personality-system)
8. [Mood History & Favorites](#mood-history--favorites)

---

## Architecture Overview

Pet DJ uses **MVVM (Model-View-ViewModel)** with SwiftUI's `@Observable` macro introduced in iOS 17.

```
View  ──observes──▶  ViewModel  ──calls──▶  Service / Helper
  ▲                      │
  └──── UI updates ───────┘
```

Views never directly mutate data. They call ViewModel methods, which update `@Observable` state, which SwiftUI automatically re-renders.

---

## State Management

### @Observable vs ObservableObject

This app uses the **modern `@Observable` macro** (iOS 17+), not the legacy `ObservableObject` pattern:

```swift
// ✅ Modern (iOS 17+)
@Observable
class PetDJViewModel {
    var songs: [Song] = []
    var selectedMood: Mood? = nil
}

// In views:
@State private var viewModel = PetDJViewModel()

// ❌ Legacy (pre iOS 17)
class PetDJViewModel: ObservableObject {
    @Published var songs: [Song] = []
}
@StateObject private var viewModel = PetDJViewModel()
```

### Environment Passing

`PetDJViewModel` is passed down to `SongListView` via SwiftUI's environment:

```swift
SongListView(songs: viewModel.songs)
    .environment(viewModel)

// In SongListView:
@Environment(PetDJViewModel.self) var viewModel
```

---

## Data Layer

### Song Model

```swift
struct Song: Identifiable, Codable {
    let id: String
    let title: String
    let artist: String
    let artworkURL: URL?
    let previewURL: URL?
}
```

`Codable` conformance is required to encode/decode songs for UserDefaults persistence (favorites).

### UserDefaultsManager

All local persistence goes through `UserDefaultsManager`. Keys used:

| Key | Type | Purpose |
|---|---|---|
| `isOnboardingDone` | Bool | First launch flag |
| `username` | String | Pet's name for the user |
| `selectedEras` | [String] | Era preferences from onboarding |
| `favoriteGenre` | String | Most recently played genre |
| `lastMood` | String | Last selected mood raw value |
| `moodHistory` | Data (JSON) | Array of mood + date entries |
| `favoriteSongs` | Data (JSON) | Array of saved Song objects |
| `playCount_<Genre>` | Int | Play count per genre (Pop, Lo-Fi, etc.) |

---

## Music API Integration

### iTunes Search API

The app uses the **iTunes Search API**: free, no authentication required.

**Endpoint:**
```
GET https://itunes.apple.com/search?term={query}&entity=song&limit={limit}&offset={offset}
```

**Query construction** (`Mood.searchQuery`):

Each mood maps to a base query, optionally combined with a randomly selected era suffix from the user's preferences:

```swift
// Mood: .happy + Era: .s90s
// Result: "feel good pop hits 90s hits"
var searchQuery: String {
    let savedEras = UserDefaults.standard.array(forKey: "selectedEras")
    let eraSuffix = savedEras.randomElement()?.searchSuffix ?? ""
    return eraSuffix.isEmpty ? base : "\(base) \(eraSuffix)"
}
```

**Response parsing:**

```swift
// iTunes returns JSON with a "results" array
{
  "resultCount": 10,
  "results": [
    {
      "trackId": 123456,
      "trackName": "Song Title",
      "artistName": "Artist",
      "artworkUrl100": "https://...",
      "previewUrl": "https://..."
    }
  ]
}
```

---

## Audio Playback

### AudioPlayerManager

A singleton `@Observable` class wrapping `AVPlayer`:

```swift
@Observable
class AudioPlayerManager {
    static let shared = AudioPlayerManager()
    private var player: AVPlayer?
    var currentlyPlayingID: String?
    var isPlaying: Bool = false
    var sessionMoodLogged = false
}
```

**Play logic:**
1. If tapping the same song → toggle play/pause
2. If tapping a new song → stop current, start new
3. On first play per mood session → log mood entry to history

**Progress tracking:**

Since iTunes previews are always 30 seconds, progress is calculated using a `Timer` with elapsed time rather than querying `AVPlayer.currentTime()`:

```swift
let totalDuration: Double = 30.0
let startTime = Date()
timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
    let elapsed = Date().timeIntervalSince(startTime)
    progress[id] = min(elapsed / totalDuration, 1.0)
}
```

---

## Pagination

Pagination is handled in `PetDJViewModel` using `offset` passed to the iTunes API.

### Key properties

```swift
private var currentQuery: String = ""   // Fixed at mood selection
private var currentPage: Int = 0
private let songsPerPage: Int = 10
private var hasMoreSongs: Bool = true
var isLoadingMore: Bool = false
```

### Flow

1. User selects a mood → `currentQuery` is fixed, `currentPage` resets to 0
2. `SongListView` detects the last visible song → triggers `loadMoreSongs()`
3. `loadMoreSongs()` fetches `offset = currentPage * songsPerPage`
4. If response is empty → `hasMoreSongs = false`, stops triggering

> ⚠️ `currentQuery` must be fixed at mood selection time. `Mood.searchQuery` uses `randomElement()` internally, so calling it on every page load would produce different queries and inconsistent results.

---

## Pet Personality System

The pet's message is generated by `PetPersonalityService.message(for:favGenre:)` and combines:

1. **Username** — personalized greeting if set during onboarding
2. **Current mood** — mood-specific base message
3. **Listening habits** — compares current genre to most-played genre:

```swift
let mostPlayed = UserDefaultsManager.getMostPlayedGenre()

if let mostPlayed, mostPlayed != favGenre {
    // "You've been on a Lo-Fi kick lately 🎵"
} else if let genre = favGenre {
    // "I know you love Pop 🎵"
}
```

Play counts are incremented each time `AudioPlayerManager.play()` is called, keyed by the current favorite genre (`playCount_Lo-Fi`, `playCount_Pop`, etc.).

---

## Mood History & Favorites

### Mood History

A mood entry is saved **only when the user plays a song** (not on mood selection), using a session flag:

```swift
// AudioPlayerManager
if !sessionMoodLogged, let mood = UserDefaultsManager.getLastMood() {
    UserDefaultsManager.saveMoodEntry(mood)
    sessionMoodLogged = true
}

// Reset flag when mood changes (PetDJViewModel)
AudioPlayerManager.shared.sessionMoodLogged = false
```

Each entry stores:
```json
{ "mood": "chill", "date": "2026-05-09T14:30:00Z" }
```

### Favorites

Songs are saved as a `[Song]` array encoded with `JSONEncoder` in UserDefaults. The `Song` model conforms to `Codable` for this purpose. Favorites persist across sessions and can be played directly from `FavoritesView`.
