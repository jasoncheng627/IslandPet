import ActivityKit
import Foundation

enum Mood: String, Codable, Hashable {
    case happy, jealous, sulking, sleepy
}

struct PetAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var mood: Mood = .happy
        var line: String = "我上島了"
        /// Set while the person is in another AI's app.
        var awaySince: Date?
        var rival: String = ""
        var hearts: Int = 0
        var city: String = "台北"
        var weather: String = ""
        var night: Bool = false
    }

    var name: String = "小籠包"
}
