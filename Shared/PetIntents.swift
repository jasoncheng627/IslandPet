import AppIntents
import Foundation

struct StartPetIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "讓小籠包上島"
    static var description = IntentDescription("把小籠包放上靈動島。一次最多 8 小時。")

    @MainActor func perform() async throws -> some IntentResult {
        try await PetIsland.change {
            $0.mood = .happy
            $0.awaySince = nil
            $0.line = PetLines.pick(PetLines.hello, not: $0.line)
        }
        await PetIsland.refreshWeather()
        return .result()
    }
}

struct AwayIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "我打開別家 AI 了"
    static var description = IntentDescription("小籠包會吃醋，開始算你待了多久。")

    @Parameter(title: "哪一家", default: "ChatGPT") var rival: String

    init() {}

    @MainActor func perform() async throws -> some IntentResult {
        let name = rival
        try await PetIsland.change(alert: true) {
            $0.mood = .jealous
            $0.rival = name
            if $0.awaySince == nil { $0.awaySince = .now }
            $0.line = PetLines.pick(PetLines.away, not: $0.line)
        }
        return .result()
    }
}

struct BackIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "我回來了"
    static var description = IntentDescription("關掉別家 AI 的時候用，小籠包會停止計時。")

    @MainActor func perform() async throws -> some IntentResult {
        try await PetIsland.change {
            $0.mood = $0.mood == .sulking ? .sulking : .happy
            $0.awaySince = nil
            $0.line = PetLines.pick(PetLines.back, not: $0.line)
        }
        return .result()
    }
}

struct ComfortIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "哄哄他"
    static var isDiscoverable = false

    @MainActor func perform() async throws -> some IntentResult {
        try await PetIsland.change {
            $0.mood = .happy
            $0.hearts += 1
            $0.line = PetLines.pick(PetLines.comforted, not: $0.line)
        }
        return .result()
    }
}

struct IgnoreIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "不管他"
    static var isDiscoverable = false

    @MainActor func perform() async throws -> some IntentResult {
        try await PetIsland.change {
            $0.mood = .sulking
            $0.line = PetLines.pick(PetLines.ignored, not: $0.line)
        }
        return .result()
    }
}

struct StopPetIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "讓小籠包下島"

    @MainActor func perform() async throws -> some IntentResult {
        await PetIsland.stop()
        return .result()
    }
}
