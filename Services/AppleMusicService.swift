import Foundation

class AppleMusicService {
    
    func search(query: String, limit: Int = 10, offset: Int = 0) async throws -> [Song] {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "https://itunes.apple.com/search?term=\(encoded)&entity=song&limit=\(limit)"
        
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let allResults = try parseSongs(from: data)
        
        // Simulate pagination by slicing the results
        let startIndex = min(offset, allResults.count)
        let endIndex = min(offset + limit, allResults.count)
        
        return Array(allResults[startIndex..<endIndex])
    }
    
    private func parseSongs(from data: Data) throws -> [Song] {
        guard
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
            let results = json["results"] as? [[String: Any]]
        else { return [] }
        
        return results.compactMap { item in
            guard
                let id = item["trackId"] as? Int,
                let title = item["trackName"] as? String,
                let artist = item["artistName"] as? String
            else { return nil }
            
            let artworkURL = (item["artworkUrl100"] as? String).flatMap { URL(string: $0) }
            let previewURL = (item["previewUrl"] as? String).flatMap { URL(string: $0) }
            
            return Song(id: String(id), title: title, artist: artist,
                        artworkURL: artworkURL, previewURL: previewURL)
        }
    }
}
