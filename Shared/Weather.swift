import Foundation

enum City: String, CaseIterable, Identifiable {
    case taipei = "台北", melbourne = "墨爾本"
    var id: String { rawValue }
    var place: (Double, Double) { self == .taipei ? (25.04, 121.56) : (-37.81, 144.96) }
}

enum Weather {
    private struct Reply: Decodable {
        struct Current: Decodable {
            let temperature_2m: Double
            let weather_code: Int
            let is_day: Int
        }
        let current: Current
    }

    /// Open-Meteo: free, no key, and it gets only the rounded place of the chosen city.
    static func now(in city: City) async -> (text: String, night: Bool)? {
        let (lat, lon) = city.place
        guard let url = URL(string: "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,weather_code,is_day") else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        guard let (data, _) = try? await URLSession.shared.data(for: request),
              let reply = try? JSONDecoder().decode(Reply.self, from: data) else { return nil }
        let word: String
        switch reply.current.weather_code {
        case 0, 1: word = "晴"
        case 2, 3: word = "陰"
        case 45, 48: word = "霧"
        case 71...77, 85, 86: word = "雪"
        case 95...99: word = "雷雨"
        default: word = "雨"
        }
        return ("\(Int(reply.current.temperature_2m.rounded()))° \(word)", reply.current.is_day == 0)
    }
}
