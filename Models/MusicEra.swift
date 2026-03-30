import Foundation

enum MusicEra: String, CaseIterable, Identifiable, Hashable {
    case s2020s = "2020s"
    case s2010s = "2010s"
    case s2000s = "2000s"
    case s90s   = "90s"
    case s80s   = "80s"
    case mixed  = "mixed"

    var id: String { rawValue }

    var label: String { rawValue }

    var emoji: String {
        switch self {
        case .s2020s: return "🔥"
        case .s2010s: return "✨"
        case .s2000s: return "💿"
        case .s90s:   return "📼"
        case .s80s:   return "🎸"
        case .mixed:  return "🎲"
        }
    }

    var searchSuffix: String {
        switch self {
        case .s2020s: return "2020s hits"
        case .s2010s: return "2010s hits"
        case .s2000s: return "2000s hits"
        case .s90s:   return "90s hits"
        case .s80s:   return "80s hits"
        case .mixed:  return ""
        }
    }
}
