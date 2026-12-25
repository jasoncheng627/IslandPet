import ActivityKit
import AudioToolbox
import Foundation
import UserNotifications

extension Notification.Name { static let petChanged = Notification.Name("petChanged") }

/// Keeps the one Live Activity: starts it, changes it, ends it. All of it runs in the app's own process.
@MainActor
enum PetIsland {
    static let stateKey = "state", nagKey = "nag", startedKey = "startedAt"

    static var current: Activity<PetAttributes>? {
        Activity<PetAttributes>.activities.first { $0.activityState == .active || $0.activityState == .stale }
    }

    static var saved: PetAttributes.ContentState {
        get {
            var state = PetAttributes.ContentState()
            state.line = Lang.chosen(PetLines.hello[0])
            if let data = UserDefaults.standard.data(forKey: stateKey), let old = try? JSONDecoder().decode(PetAttributes.ContentState.self, from: data) { state = old }
            state.lang = Lang.chosen
            return state
        }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: stateKey) }
    }

    private static var age: TimeInterval { Date.now.timeIntervalSince1970 - UserDefaults.standard.double(forKey: startedKey) }

    /// Changes the state, on the island too. With `alert`, the island opens by itself for a moment.
    /// With `renewAfter`, an activity older than that makes room for a new one, which has its full 8 hours again.
    static func change(alert: Bool = false, cry: Voice.Cry? = nil, start: Bool = true, renewAfter: TimeInterval? = nil, _ edit: (inout PetAttributes.ContentState) -> Void) async throws {
        var state = saved
        edit(&state)
        saved = state
        NotificationCenter.default.post(name: .petChanged, object: nil)
        let content = ActivityContent(state: state, staleDate: nil)
        if let cry, Voice.inFront { Voice.play(cry, state.pet) }
        // away from the app only an alert can make a sound
        let ring = alert || (cry != nil && Voice.on && !Voice.inFront)
        if let limit = renewAfter, current != nil, age > limit { await hide() }
        if let activity = current {
            await activity.update(content, alertConfiguration: ring ? note(state, cry) : nil)
        } else if start, ActivityAuthorizationInfo().areActivitiesEnabled {
            let activity = try Activity.request(attributes: PetAttributes(), content: content, pushType: nil)
            UserDefaults.standard.set(Date.now.timeIntervalSince1970, forKey: startedKey)
            if alert {
                // a new one opens only with an alert of its own
                try? await Task.sleep(for: .seconds(0.6))
                await activity.update(content, alertConfiguration: note(state, cry))
            }
        }
        if alert { AudioServicesPlaySystemSound(kSystemSoundID_Vibrate) }
    }

    private static func note(_ state: PetAttributes.ContentState, _ cry: Voice.Cry?) -> AlertConfiguration {
        AlertConfiguration(title: LocalizedStringResource(stringLiteral: state.pet.name(state.lang)), body: LocalizedStringResource(stringLiteral: state.line), sound: Voice.inFront ? .named("silent.caf") : Voice.alert(cry, state.pet))
    }

    /// An update right after an alert can close the opened island, so what follows waits.
    private static let openTime = Duration.seconds(6)

    /// A few poses in a row. Each one is an update, and the system moves smoothly from one to the next.
    private static func play(_ poses: [(Pose, Double)]) async {
        for (pose, seconds) in poses {
            try? await change(start: false) { $0.pose = pose }
            try? await Task.sleep(for: .seconds(seconds))
        }
        try? await change(start: false) { $0.pose = .idle }
    }

    static func show() async throws {
        try await change(renewAfter: 60) {
            $0.pose = .idle
            if $0.awaySince == nil, $0.mood == .happy { $0.line = PetLines.pick(PetLines.hello, for: $0, extra: .happy) }
        }
        await refreshWeather()
    }

    static func hide() async {
        for activity in Activity<PetAttributes>.activities { await activity.end(nil, dismissalPolicy: .immediate) }
    }

    // MARK: Away and back

    /// An AI's app was opened: its own one, one it does not mind, or a rival.
    static func opened(_ ai: String) async throws {
        if ai == Main.ai || ai == saved.pet.ownAI { try await visitMain(ai) } else if !Main.calm.contains(ai) { try await leave(for: ai) }
    }

    private static func visitMain(_ ai: String) async throws {
        endVisit()
        let first = Date.now.timeIntervalSince1970 - UserDefaults.standard.double(forKey: "mainAt") > 600
        UserDefaults.standard.set(Date.now.timeIntervalSince1970, forKey: "mainAt")
        try await change(alert: true, cry: .happy, renewAfter: 4 * 3600) {
            $0.mood = .happy
            $0.pose = .love
            $0.awaySince = nil
            if first { $0.hearts += 1 }
            $0.line = PetLines.pick(Main.lines(ai), for: $0)
        }
        Today.edit { $0.loyal = ($0.loyal ?? 0) + 1 }
        try? await Task.sleep(for: openTime)
        try? await change(start: false) { $0.pose = .idle }
        await refreshWeather()
    }

    static func leave(for rival: String) async throws {
        // straight from one AI to the next: the "closed" of the first can come after the "opened" of the second
        if saved.awaySince != nil { UserDefaults.standard.set(Date.now.timeIntervalSince1970, forKey: "switchedAt") }
        endVisit()
        try await change(alert: true, cry: .mad, renewAfter: 4 * 3600) {
            $0.mood = .jealous
            $0.pose = .idle
            $0.rival = rival
            $0.awaySince = .now
            $0.line = PetLines.pick(PetLines.away, for: $0, extra: .jealous, rival: rival)
        }
        Today.edit { $0.visits += 1; $0.byRival[rival, default: 0] += 1 }
        await nag(about: rival)
        try? await Task.sleep(for: openTime)
        guard saved.rival == rival, saved.awaySince != nil else { return }
        await play([(.squash, 0.25), (.left, 0.2), (.right, 0.2), (.left, 0.2), (.right, 0.2)])
        await refreshWeather()
    }

    static func comeBack() async throws {
        if saved.awaySince != nil, Date.now.timeIntervalSince1970 - UserDefaults.standard.double(forKey: "switchedAt") < 3 { return }
        if saved.awaySince == nil, saved.mood == .happy {
            // its own AI was closed: nothing to say
            try await change(renewAfter: 4 * 3600) { _ in }
            return
        }
        endVisit()
        try await change(renewAfter: 4 * 3600) {
            $0.awaySince = nil
            if $0.mood == .sulking {
                $0.line = PetLines.pick(PetLines.stillAngry, for: $0)
            } else {
                $0.mood = .happy
                $0.line = PetLines.pick(PetLines.back, for: $0, extra: .happy)
            }
        }
        if saved.mood == .happy { await play([(.stretch, 0.25), (.squash, 0.2), (.stretch, 0.25)]) }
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
        try await give(PetLines.comforted, hearts: 1, pose: .love)
        await play([(.love, 0.7), (.left, 0.25), (.right, 0.25), (.love, 0.6)])
    }

    static func feed(_ choice: String? = nil) async throws {
        let snack = choice ?? Food.random(for: saved.pet)
        let best = snack == Food.favourite(saved.pet)
        try await change(start: false) { $0.snack = snack; $0.pose = .snack }
        try? await Task.sleep(for: .seconds(0.45))
        await play([(.bite, 0.3), (.squash, 0.18), (.stretch, 0.18), (.squash, 0.18)])
        try await give(best ? PetLines.favourite : PetLines.fed, hearts: best ? 2 : 1, pose: .love)
        await play([(.love, 0.8)])
    }

    static func poke() async throws {
        try await give(PetLines.poked, hearts: 0, pose: .squash)
        await play([(.squash, 0.18), (.stretch, 0.18), (.left, 0.16), (.right, 0.16), (.left, 0.16)])
    }

    static func ignore() async throws {
        try await change(cry: .mad) {
            $0.mood = .sulking
            $0.pose = .squash
            $0.line = PetLines.pick(PetLines.ignored, for: $0)
        }
        Voice.say(saved.line, saved.pet, saved.lang)
        await play([(.squash, 0.6)])
    }

    private static func give(_ lines: [Phrase], hearts: Int, pose: Pose) async throws {
        try await change(cry: pose == .love ? .love : .poke) {
            $0.mood = .happy
            $0.pose = pose
            $0.awaySince = nil
            $0.hearts += hearts
            $0.line = PetLines.pick(lines, for: $0)
        }
        Voice.say(saved.line, saved.pet, saved.lang)
    }

    // MARK: Reminders while away

    static let nags: [(minutes: Int, text: Phrase)] = [
        (5, Phrase("五分鐘了喔", "Five minutes already")), (15, Phrase("十五分鐘，我有在數", "Fifteen. I'm counting")), (30, Phrase("半小時了，你還記得我嗎", "Half an hour. Remember me?")),
    ]

    private static func nag(about rival: String) async {
        guard UserDefaults.standard.bool(forKey: nagKey) else { return }
        let state = saved, l = state.lang
        for item in nags {
            let content = UNMutableNotificationContent()
            content.title = "\(state.pet.name(l))：\(l(item.text))"
            content.body = l("你還在 \(rival)", "You're still with \(rival)")
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: Double(item.minutes) * 60, repeats: false)
            try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "nag\(item.minutes)", content: content, trigger: trigger))
        }
    }

    // MARK: Weather

    static func refreshWeather() async {
        let place = Place.chosen
        guard let now = await Weather.now(at: place) else { return }
        try? await change(start: false) {
            $0.city = Place.quick.contains(place) ? $0.lang(place.name, englishName(place)) : place.name
            $0.temperature = now.temperature
            $0.sky = now.sky
            $0.night = now.night
        }
    }

    static func englishName(_ place: Place) -> String {
        ["台北": "Taipei", "墨爾本": "Melbourne", "東京": "Tokyo", "紐約": "New York", "倫敦": "London"][place.name] ?? place.name
    }
}

/// The day's visits to other AIs. It stays on this iPhone.
struct Today: Codable {
    var day = Today.stamp
    var visits = 0
    /// Visits to its own AI.
    var loyal: Int?
    var seconds: TimeInterval = 0
    var byRival: [String: Int] = [:]

    static var stamp: String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: .now)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }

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
