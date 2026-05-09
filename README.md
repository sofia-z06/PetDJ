# 🎧 PetDJ

> A mood-based music companion app for iOS, your virtual pet finds the perfect songs based on how you feel.

---

## Overview

PetDJ is a native iOS app built with SwiftUI where a virtual pet reacts to your mood and recommends music accordingly. Select a mood, and your pet will fetch real songs from the iTunes catalog with 30-second previews to play instantly.

---

## Features

- 🐾 **Virtual pet companion** | changes personality and emoji based on your mood
- 🎵 **Mood-based music recommendations** | 6 moods: Happy, Sad, Chill, Focus, Energy, Surprise
- 🕰️ **Music era preferences** | filter recommendations by decade (80s through 2020s)
- ▶️ **30-second audio previews** | play songs directly in the app via AVPlayer
- 📜 **Infinite scroll pagination** | loads more songs as you scroll
- ❤️ **Favorites system** | save songs locally for later
- 📅 **Mood history** | log of every mood session where you played a song
- 🧠 **Listening habits memory** | pet references your most-played genre over time
- 🌗 **Dark/Light mode support** | automatic via system appearance

---

## Tech Stack

| Layer | Technology |
|---|---|
| Language | Swift 5.9+ |
| UI Framework | SwiftUI |
| Architecture | MVVM |
| State Management | `@Observable` macro (iOS 17+) |
| Audio | AVFoundation / AVPlayer |
| Data Persistence | UserDefaults |
| Music API | iTunes Search API (free, no auth) |
| Platform | iOS 26 / Xcode 26 |

---

## Getting Started

### Requirements
- Xcode 26+
- iOS 26 simulator or physical device
- Internet connection (iTunes API)

### Installation

```bash
git clone https://github.com/sofia-z06/PetDJ.git
cd PetDJ
open PetDJ.xcodeproj
```

Then press **Run** (⌘R) in Xcode.

> No API keys or paid accounts required, the app uses the free iTunes Search API.

---

## Architecture

The app follows **MVVM** (Model-View-ViewModel):

- **Models** hold data structures (`Song`, `Mood`, `MusicEra`)
- **ViewModel** (`PetDJViewModel`) manages app state and business logic
- **PetDJ** are purely declarative and observe the ViewModel via `@Observable`
- **Services** handle external concerns (API calls, pet messages)
- **Helpers** manage cross-cutting concerns (audio playback, persistence)

---
## Author
- Sofia ZGUIRI