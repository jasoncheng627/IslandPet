import ActivityKit
import Foundation

enum Mood: String, Codable, Hashable, CaseIterable {
    case happy, jealous, sulking
}

enum Pet: String, Codable, Hashable, CaseIterable, Identifiable {
    case bun = "小籠包", bear = "胖熊", cat = "胖貓", half = "半半"
    var id: String { rawValue }
}

struct PetAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var pet: Pet = .bun
        var mood: Mood = .happy
        var line: String = "嗨，我在這裡"
        /// Set while the person is in another AI's app.
        var awaySince: Date?
        var rival: String = ""
        var hearts: Int = 0
        var city: String = "台北"
        var weather: String = ""
        var night: Bool = false
    }

    var name: String = "IslandPet"

    /// A visit longer than this is taken for one whose end was missed.
    static let longestVisit: TimeInterval = 3 * 3600
}

/// How close the two are, by the hearts given.
enum Bond {
    static let steps: [(hearts: Int, name: String)] = [(0, "剛認識"), (5, "有點熟"), (15, "好朋友"), (30, "黏住你了"), (60, "一輩子")]
    static func name(_ hearts: Int) -> String { steps.last { $0.hearts <= hearts }?.name ?? steps[0].name }
    static func next(_ hearts: Int) -> Int? { steps.first { $0.hearts > hearts }?.hearts }
}
