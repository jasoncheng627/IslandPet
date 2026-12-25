import AppIntents

struct PetShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: StartPetIntent(), phrases: ["打開\(.applicationName)寵物"], shortTitle: "放到靈動島", systemImageName: "sparkles")
        AppShortcut(intent: AwayIntent(), phrases: ["\(.applicationName)我去別家了"], shortTitle: "打開 AI 了", systemImageName: "figure.walk")
        AppShortcut(intent: BackIntent(), phrases: ["\(.applicationName)我回來了"], shortTitle: "回來了", systemImageName: "house.fill")
    }
}
