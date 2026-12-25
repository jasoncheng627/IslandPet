import ActivityKit
import AudioToolbox
import Foundation
import UserNotifications

/// Keeps the one Live Activity: starts it, changes it, ends it. All of it runs in the app's own process.
@MainActor
enum PetIsland {
    static let stateKey = "state", cityKey = "city", nagKey = "nag", startedKey = "startedAt"

    static var current: Activity<PetAttributes>? {
        Activity<PetAttributes>.activities.first { $0.activityState == .active || $0.activityState == .stale }
    }

    static var saved: PetAttributes.ContentState {
        get {
            guard let data = UserDefaults.standard.data(forKey: stateKey),
                  let state = try? JSONDecoder().decode(PetAttributes.ContentState.self, from: data) else { return .init() }
            return state
        }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: stateKey) }
    }

    /// Changes the state, on the island too. With `alert`, the island opens by itself for a moment.
    /// With `renewAfter`, an activity older than that makes room for a new one, which has its full 8 hours again.
    static func change(alert: Bool = false, start: Bool = true, renewAfter: TimeInterval? = nil, _ edit: (inout PetAttributes.ContentState) -> Void) async throws {
        var state = saved
        edit(&state)
        saved = state
        let content = ActivityContent(state: state, staleDate: nil)
        if let limit = renewAfter, current != nil, age > limit { await hide() }
        if let activity = current {
            let note = alert ? AlertConfiguration(title: LocalizedStringResource(stringLiteral: state.pet.rawValue), body: LocalizedStringResource(stringLiteral: state.line), sound: .default) : nil
            await activity.update(content, alertConfiguration: note)
        } else if start, ActivityAuthorizationInfo().areActivitiesEnabled {
            _ = try Activity.request(attributes: PetAttributes(), content: content, pushType: nil)
            UserDefaults.standard.set(Date.now.timeIntervalSince1970, forKey: startedKey)
        }
        if alert { AudioServicesPlaySystemSound(kSystemSoundID_Vibrate) }
    }

    private static var age: TimeInterval { Date.now.timeIntervalSince1970 - UserDefaults.standard.double(forKey: startedKey) }

    static func show() async throws {
        try await change(renewAfter: 60) { _ in }
        await refreshWeather()
    }

    static func hide() async {
        for activity in Activity<PetAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    // MARK: Away and back

    static func leave(for rival: String) async throws {
        endVisit()
        try await change(alert: true, renewAfter: 4 * 3600) {
            $0.mood = .jealous
            $0.rival = rival
            $0.awaySince = .now
            $0.line = PetLines.pick(PetLines.away, pet: $0.pet, mood: .jealous, not: $0.line)
        }
        Today.edit { $0.visits += 1 }
        await nag(about: rival)
        await refreshWeather()
    }

    static func comeBack() async throws {
        endVisit()
        try await change(renewAfter: 4 * 3600) {
            $0.awaySince = nil
            if $0.mood == .sulking {
                $0.line = PetLines.pick(PetLines.stillAngry, pet: $0.pet, mood: .sulking, not: $0.line)
            } else {
                $0.mood = .happy
                $0.line = PetLines.pick(PetLines.back, pet: $0.pet, mood: .happy, not: $0.line)
            }
        }
        await refreshWeather()
    }

    /// Adds the running visit to the day's sum and calls off the reminders.
    private static func endVisit() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: nags.map { "nag\($0.minutes)" })
        guard let since = saved.awaySince else { return }
        let seconds = Date.now.timeIntervalSince(since)
        if seconds > 0, seconds < PetAttributes.longestVisit { Today.edit { $0.seconds += seconds } }
        saved.awaySince = nil
    }

    // MARK: What the buttons do

    static func comfort() async throws {
        endVisit()
        try await give(PetLines.comforted, hearts: 1)
    }

    static func feed() async throws { try await give(PetLines.fed, hearts: 1) }
    static func poke() async throws { try await give(PetLines.poked, hearts: 0) }

    static func ignore() async throws {
        try await change {
            $0.mood = .sulking
            $0.line = PetLines.pick(PetLines.ignored, pet: $0.pet, mood: .sulking, not: $0.line)
        }
    }

    private static func give(_ lines: [String], hearts: Int) async throws {
        try await change {
            $0.mood = .happy
            $0.awaySince = nil
            $0.hearts += hearts
            $0.line = PetLines.pick(lines, pet: $0.pet, mood: .sulking, not: $0.line)
        }
    }

    // MARK: Reminders while away

    static let nags: [(minutes: Int, text: String)] = [(5, "五分鐘了喔"), (15, "十五分鐘，我有在數"), (30, "半小時了，你還記得我嗎")]

    private static func nag(about rival: String) async {
        guard UserDefaults.standard.bool(forKey: nagKey) else { return }
        for item in nags {
            let content = UNMutableNotificationContent()
            content.title = "\(saved.pet.rawValue)：\(item.text)"
            content.body = "你還在 \(rival)"
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: Double(item.minutes) * 60, repeats: false)
            try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "nag\(item.minutes)", content: content, trigger: trigger))
        }
    }

    // MARK: Weather

    static func refreshWeather() async {
        let city = City(rawValue: UserDefaults.standard.string(forKey: cityKey) ?? "") ?? .taipei
        guard let now = await Weather.now(in: city) else { return }
        try? await change(start: false) {
            $0.city = city.rawValue
            $0.weather = now.text
            $0.night = now.night
        }
    }
}

/// The day's visits to other AIs. It stays on this iPhone.
struct Today: Codable {
    var day = Today.stamp
    var visits = 0
    var seconds: TimeInterval = 0

    static var stamp: String { Date.now.formatted(.iso8601.year().month().day()) }

    static var now: Today {
        guard let data = UserDefaults.standard.data(forKey: "today"),
              let today = try? JSONDecoder().decode(Today.self, from: data), today.day == stamp else { return Today() }
        return today
    }

    static func edit(_ change: (inout Today) -> Void) {
        var today = now
        change(&today)
        UserDefaults.standard.set(try? JSONEncoder().encode(today), forKey: "today")
    }
}
