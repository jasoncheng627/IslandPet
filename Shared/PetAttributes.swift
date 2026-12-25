import ActivityKit
import Foundation

enum Mood: String, Codable, Hashable, CaseIterable { case happy, jealous, sulking }

enum Pet: String, Codable, Hashable, CaseIterable, Identifiable {
    case bun = "小籠包", bear = "胖熊", cat = "胖貓", half = "半半"
    case rabbit = "兔兔", panda = "熊貓", frog = "青蛙", penguin = "企鵝", chick = "小雞", ghost = "小鬼", onigiri = "飯糰", boba = "珍奶", toast = "吐司"
    // pictures by the community, see ART-LICENSE.md
    case claudia = "Claude 御姐", whale = "大肥魚", dragon = "GPT 白龍", imp = "Grok 小惡魔"
    var id: String { rawValue }

    /// The start of its pictures' names, for a pet that is a picture and not drawn in code.
    var picture: String? {
        switch self {
        case .claudia: "claudia"
        case .whale: "whale"
        case .dragon: "dragon"
        case .imp: "imp"
        default: nil
        }
    }

    /// The AI that it stands for: it is never jealous of itself.
    var ownAI: String? {
        switch self {
        case .claudia: "Claude"
        case .whale: "DeepSeek"
        case .dragon: "ChatGPT"
        case .imp: "Grok"
        default: nil
        }
    }

    func name(_ l: Lang) -> String {
        switch self {
        case .bun: l("小籠包", "Dumpling")
        case .bear: l("胖熊", "Bear")
        case .cat: l("胖貓", "Cat")
        case .half: l("半半", "Halfy")
        case .rabbit: l("兔兔", "Bunny")
        case .panda: l("熊貓", "Panda")
        case .frog: l("青蛙", "Frog")
        case .penguin: l("企鵝", "Penguin")
        case .chick: l("小雞", "Chick")
        case .ghost: l("小鬼", "Ghost")
        case .onigiri: l("飯糰", "Onigiri")
        case .boba: l("珍奶", "Boba")
        case .toast: l("吐司", "Toast")
        case .claudia: l("Claude 御姐", "Claude Lady")
        case .whale: l("大肥魚", "Big Fat Fish")
        case .dragon: l("GPT 白龍", "GPT Dragon")
        case .imp: l("Grok 小惡魔", "Grok Imp")
        }
    }
}

enum Hat: String, Codable, Hashable, CaseIterable, Identifiable {
    case none, santa, crown, bow, party, shades
    var id: String { rawValue }
    func name(_ l: Lang) -> String {
        switch self {
        case .none: l("不戴", "None")
        case .santa: l("聖誕帽", "Santa hat")
        case .crown: l("皇冠", "Crown")
        case .bow: l("蝴蝶結", "Bow")
        case .party: l("派對帽", "Party hat")
        case .shades: l("墨鏡", "Shades")
        }
    }
}

enum Backdrop: String, Codable, Hashable, CaseIterable, Identifiable {
    case auto, room, night, beach, forest, city, snow, cafe, space, spa, party
    var id: String { rawValue }
    func name(_ l: Lang) -> String {
        switch self {
        case .auto: l("跟天氣走", "By weather")
        case .room: l("房間", "Room")
        case .night: l("星空", "Night")
        case .beach: l("海邊", "Beach")
        case .forest: l("森林", "Forest")
        case .city: l("城市", "City")
        case .snow: l("雪地", "Snow")
        case .cafe: l("咖啡店", "Café")
        case .space: l("太空", "Space")
        case .spa: l("溫泉", "Hot spring")
        case .party: l("派對", "Party")
        }
    }

    /// The place that is really drawn.
    func place(sky: Sky, night isNight: Bool) -> Backdrop {
        guard self == .auto else { return self }
        if sky == .snow { return .snow }
        if isNight { return .night }
        switch sky {
        case .clear: return .beach
        case .cloud, .fog: return .forest
        default: return .room
        }
    }
}

enum Sky: String, Codable, Hashable {
    case clear, cloud, fog, rain, snow, storm
    func name(_ l: Lang) -> String {
        switch self {
        case .clear: l("晴", "Clear")
        case .cloud: l("陰", "Cloudy")
        case .fog: l("霧", "Fog")
        case .rain: l("雨", "Rain")
        case .snow: l("雪", "Snow")
        case .storm: l("雷雨", "Storm")
        }
    }
    func icon(night: Bool) -> String {
        switch self {
        case .clear: night ? "moon.fill" : "sun.max.fill"
        case .cloud: "cloud.fill"
        case .fog: "cloud.fog.fill"
        case .rain: "cloud.rain.fill"
        case .snow: "cloud.snow.fill"
        case .storm: "cloud.bolt.rain.fill"
        }
    }
}

/// One frame of a little move. The app sends a few in a row, and the system fills in between.
enum Pose: String, Codable, Hashable { case idle, squash, stretch, left, right, snack, bite, love }

struct PetAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var pet: Pet = .bun
        var hat: Hat = .none
        var backdrop: Backdrop = .auto
        var mood: Mood = .happy
        var pose: Pose = .idle
        var snack: String = "🍪"
        var lang: Lang = .hant
        var line: String = "嗨，我在這裡"
        /// Set while the person is in another AI's app.
        var awaySince: Date?
        var rival: String = ""
        var hearts: Int = 0
        var city: String = ""
        var temperature: String = ""
        var sky: Sky = .clear
        var night: Bool = false
    }

    var name: String = "IslandPet"

    /// A visit longer than this is taken for one whose end was missed.
    static let longestVisit: TimeInterval = 3 * 3600
}

/// A state saved by an older version lacks some fields: they get their first values, and the hearts stay.
extension PetAttributes.ContentState {
    init(from decoder: Decoder) throws {
        self.init()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func read<T: Decodable>(_ key: CodingKeys, _ fallback: T) -> T { ((try? c.decodeIfPresent(T.self, forKey: key)) ?? nil) ?? fallback }
        pet = read(.pet, pet); hat = read(.hat, hat); backdrop = read(.backdrop, backdrop)
        mood = read(.mood, mood); pose = read(.pose, pose); snack = read(.snack, snack)
        lang = read(.lang, lang); line = read(.line, line); rival = read(.rival, rival); hearts = read(.hearts, hearts)
        city = read(.city, city); temperature = read(.temperature, temperature); sky = read(.sky, sky); night = read(.night, night)
        awaySince = (try? c.decodeIfPresent(Date.self, forKey: .awaySince)) ?? nil
    }
}

/// How close the two are, by the hearts given.
enum Bond {
    static let steps: [(hearts: Int, name: Phrase)] = [
        (0, Phrase("剛認識", "Just met")), (5, Phrase("有點熟", "Warming up")), (15, Phrase("好朋友", "Good friends")),
        (30, Phrase("黏住你了", "Clingy")), (60, Phrase("家人", "Family")), (120, Phrase("一輩子", "For life")),
    ]
    static func name(_ hearts: Int, _ l: Lang) -> String { l((steps.last { $0.hearts <= hearts } ?? steps[0]).name) }
    static func next(_ hearts: Int) -> Int? { steps.first { $0.hearts > hearts }?.hearts }
}
