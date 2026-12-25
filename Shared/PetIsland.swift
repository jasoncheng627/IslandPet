import ActivityKit
import Foundation

/// Keeps the one Live Activity: starts it, changes it, ends it. All of it runs in the app's own process.
@MainActor
enum PetIsland {
    static let stateKey = "state", cityKey = "city"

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
    static func change(alert: Bool = false, startIfNeeded: Bool = true, _ edit: (inout PetAttributes.ContentState) -> Void) async throws {
        var state = current?.content.state ?? saved
        edit(&state)
        saved = state
        let content = ActivityContent(state: state, staleDate: nil)
        if let activity = current {
            let note = alert ? AlertConfiguration(title: "小籠包", body: LocalizedStringResource(stringLiteral: state.line), sound: .default) : nil
            await activity.update(content, alertConfiguration: note)
        } else if startIfNeeded, ActivityAuthorizationInfo().areActivitiesEnabled {
            _ = try Activity.request(attributes: PetAttributes(), content: content, pushType: nil)
        }
    }

    static func stop() async {
        for activity in Activity<PetAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    static func refreshWeather() async {
        let city = City(rawValue: UserDefaults.standard.string(forKey: cityKey) ?? "") ?? .taipei
        guard let now = await Weather.now(in: city) else { return }
        try? await change(startIfNeeded: false) {
            $0.city = city.rawValue
            $0.weather = now.text
            $0.night = now.night
        }
    }
}
