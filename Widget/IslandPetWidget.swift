import ActivityKit
import SwiftUI
import WidgetKit

@main
struct IslandPetWidgets: WidgetBundle {
    var body: some Widget { PetLiveActivity() }
}

struct PetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PetAttributes.self) { context in
            SceneView(state: context.state)
                .padding(12)
                .activityBackgroundTint(Color(red: 0.10, green: 0.09, blue: 0.10))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.bottom) {
                    SceneView(state: context.state).padding(.horizontal, 2)
                }
            } compactLeading: {
                PetView(pet: context.state.pet, mood: context.state.mood, small: true).frame(width: 25, height: 25)
            } compactTrailing: {
                if let since = context.state.awaySince {
                    AwayTimer(since: since).font(.system(size: 13, weight: .bold)).multilineTextAlignment(.trailing).frame(width: 44)
                } else {
                    HStack(spacing: 2) {
                        Image(systemName: "heart.fill").font(.system(size: 10))
                        Text("\(context.state.hearts)").font(.system(size: 13, weight: .bold)).monospacedDigit()
                    }
                    .foregroundStyle(Color(red: 0.95, green: 0.55, blue: 0.52))
                }
            } minimal: {
                PetView(pet: context.state.pet, mood: context.state.mood, small: true).frame(width: 23, height: 23)
            }
            .keylineTint(Color(red: 0.77, green: 0.42, blue: 0.30))
        }
    }
}
