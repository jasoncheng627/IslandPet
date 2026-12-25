import AppIntents

struct StartPetIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "把寵物放到靈動島"
    static var description = IntentDescription("重新放上去，再待 8 小時。可以用捷徑自動化定時執行，不用打開 App。")
    @MainActor func perform() async throws -> some IntentResult {
        try await PetIsland.show()
        return .result()
    }
}

struct StopPetIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "把寵物收起來"
    @MainActor func perform() async throws -> some IntentResult {
        await PetIsland.hide()
        return .result()
    }
}

struct RivalOptions: DynamicOptionsProvider {
    func results() async throws -> [String] { Rival.names }
}

struct AwayIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "我打開 AI 了"
    static var description = IntentDescription("選是哪一家。是主 AI 它就開心，是別家它就吃醋、開始計時。")
    @Parameter(title: "哪一家", optionsProvider: RivalOptions()) var rival: String?
    init() {}
    @MainActor func perform() async throws -> some IntentResult {
        try await PetIsland.opened( rival ?? "ChatGPT")
        return .result()
    }
}

struct BackIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "我回來了"
    static var description = IntentDescription("關掉別家 AI，或打開 Claude 的時候用。計時會停。")
    @MainActor func perform() async throws -> some IntentResult {
        try await PetIsland.comeBack()
        return .result()
    }
}

struct ComfortIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "哄哄他"
    static var isDiscoverable = false
    @MainActor func perform() async throws -> some IntentResult {
        try await PetIsland.comfort()
        return .result()
    }
}

struct IgnoreIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "不管他"
    static var isDiscoverable = false
    @MainActor func perform() async throws -> some IntentResult {
        try await PetIsland.ignore()
        return .result()
    }
}

struct FeedIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "餵一口"
    static var isDiscoverable = false
    @MainActor func perform() async throws -> some IntentResult {
        try await PetIsland.feed()
        return .result()
    }
}

struct PokeIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "戳一下"
    static var isDiscoverable = false
    @MainActor func perform() async throws -> some IntentResult {
        try await PetIsland.poke()
        return .result()
    }
}
