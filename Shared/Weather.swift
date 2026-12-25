import Foundation

struct Place: Codable, Hashable, Identifiable {
    var name: String
    var detail: String
    var latitude: Double
    var longitude: Double
    var id: String { "\(latitude),\(longitude)" }

    static let key = "place"
    static let taipei = Place(name: "台北", detail: "台灣", latitude: 25.04, longitude: 121.56)
    static let quick = [
        taipei, Place(name: "墨爾本", detail: "澳洲", latitude: -37.81, longitude: 144.96), Place(name: "東京", detail: "日本", latitude: 35.68, longitude: 139.69),
        Place(name: "紐約", detail: "美國", latitude: 40.71, longitude: -74.01), Place(name: "倫敦", detail: "英國", latitude: 51.51, longitude: -0.13),
    ]

    static var chosen: Place {
        get {
            guard let data = UserDefaults.standard.data(forKey: key), let place = try? JSONDecoder().decode(Place.self, from: data) else { return taipei }
            return place
        }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: key) }
    }
}

/// Open-Meteo: free, no key. It gets the coordinates of the chosen city, and the words typed into the search.
enum Weather {
    static let fahrenheitKey = "fahrenheit"

    private struct Reply: Decodable {
        struct Current: Decodable {
            let temperature_2m: Double
            let weather_code: Int
            let is_day: Int
        }
        let current: Current
    }

    private struct Found: Decodable {
        struct Item: Decodable {
            let name: String
            let latitude: Double
            let longitude: Double
            let country: String?
            let admin1: String?
        }
        let results: [Item]?
    }

    private static func load<T: Decodable>(_ type: T.Type, _ base: String, _ items: [String: String]) async -> T? {
        guard var parts = URLComponents(string: base) else { return nil }
        parts.queryItems = items.map { URLQueryItem(name: $0.key, value: $0.value) }
        guard let url = parts.url else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 6
        guard let (data, _) = try? await URLSession.shared.data(for: request) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    static func now(at place: Place) async -> (temperature: String, sky: Sky, night: Bool)? {
        let fahrenheit = UserDefaults.standard.bool(forKey: fahrenheitKey)
        guard let reply = await load(Reply.self, "https://api.open-meteo.com/v1/forecast", [
            "latitude": String(format: "%.2f", place.latitude), "longitude": String(format: "%.2f", place.longitude),
            "current": "temperature_2m,weather_code,is_day", "temperature_unit": fahrenheit ? "fahrenheit" : "celsius",
        ]) else { return nil }
        let sky: Sky
        switch reply.current.weather_code {
        case 0, 1: sky = .clear
        case 2, 3: sky = .cloud
        case 45, 48: sky = .fog
        case 71...77, 85, 86: sky = .snow
        case 95...99: sky = .storm
        default: sky = .rain
        }
        return ("\(Int(reply.current.temperature_2m.rounded()))°", sky, reply.current.is_day == 0)
    }

    static func search(_ text: String, _ l: Lang) async -> [Place]? {
        guard let found = await load(Found.self, "https://geocoding-api.open-meteo.com/v1/search", ["name": text, "count": "12", "language": l == .en ? "en" : "zh"]) else { return nil }
        return (found.results ?? []).map { Place(name: $0.name, detail: [$0.admin1, $0.country].compactMap { $0 }.joined(separator: "，"), latitude: $0.latitude, longitude: $0.longitude) }
    }
}
