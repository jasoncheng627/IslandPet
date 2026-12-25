import AppIntents
import SwiftUI

/// The room of the opened island: a window with the weather, the dumpling on its mat, and the time away.
struct SceneView: View {
    var state: PetAttributes.ContentState

    private let clay = Color(red: 0.77, green: 0.42, blue: 0.30)

    var body: some View {
        VStack(spacing: 8) {
            HStack(alignment: .bottom, spacing: 6) {
                window.frame(width: 82)
                VStack(spacing: 0) {
                    PetView(pet: state.pet, mood: state.mood).frame(width: 64, height: 64)
                    Ellipse().fill(Color(red: 0.89, green: 0.62, blue: 0.62)).frame(width: 78, height: 6)
                }
                .frame(maxWidth: .infinity)
                side.frame(width: 104)
            }
            HStack(spacing: 8) {
                if state.mood == .happy {
                    Button(intent: FeedIntent()) { label("餵一口") }.background(clay, in: Capsule())
                    Button(intent: PokeIntent()) { label("戳一下") }.background(Color(white: 0.24), in: Capsule())
                } else {
                    Button(intent: ComfortIntent()) { label("哄哄他") }.background(clay, in: Capsule())
                    Button(intent: IgnoreIntent()) { label("不管他") }.background(Color(white: 0.24), in: Capsule())
                }
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(.white)
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.system(size: 15, weight: .bold)).frame(maxWidth: .infinity).frame(height: 34).contentShape(Capsule())
    }

    private var window: some View {
        VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: 3).fill(state.night ? Color(red: 0.14, green: 0.18, blue: 0.32) : Color(red: 0.56, green: 0.75, blue: 0.88))
                Image(systemName: icon).font(.system(size: 17)).foregroundStyle(state.night ? Color(red: 0.98, green: 0.90, blue: 0.62) : .white)
                Rectangle().fill(Color(red: 0.55, green: 0.36, blue: 0.23)).frame(width: 2)
                RoundedRectangle(cornerRadius: 3).stroke(Color(red: 0.55, green: 0.36, blue: 0.23), lineWidth: 3)
            }
            .frame(width: 52, height: 40)
            Text(state.weather.isEmpty ? state.city : "\(state.city) \(state.weather)")
                .font(.system(size: 11, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
        }
    }

    private var icon: String {
        if state.weather.contains("雷") { return "cloud.bolt.fill" }
        if state.weather.contains("雨") { return "cloud.rain.fill" }
        if state.weather.contains("雪") { return "snowflake" }
        if state.weather.contains("陰") || state.weather.contains("霧") { return "cloud.fill" }
        return state.night ? "moon.fill" : "sun.max.fill"
    }

    private var side: some View {
        VStack(alignment: .trailing, spacing: 3) {
            Text(state.line).font(.system(size: 13, weight: .bold)).multilineTextAlignment(.trailing).lineLimit(2).fixedSize(horizontal: false, vertical: true)
            if let since = state.awaySince {
                Text("在 \(state.rival)").font(.system(size: 11)).foregroundStyle(.white.opacity(0.7)).lineLimit(1)
                AwayTimer(since: since).font(.system(size: 15, weight: .heavy))
            } else {
                Label("\(state.hearts)", systemImage: "heart.fill").font(.system(size: 13, weight: .bold)).foregroundStyle(Color(red: 0.95, green: 0.55, blue: 0.52))
                Text(Bond.name(state.hearts)).font(.system(size: 11)).foregroundStyle(.white.opacity(0.7))
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

/// Counts up by itself; the system draws it.
struct AwayTimer: View {
    var since: Date
    var body: some View {
        Text(timerInterval: since...since.addingTimeInterval(PetAttributes.longestVisit), countsDown: false)
            .monospacedDigit().multilineTextAlignment(.trailing).foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.40))
    }
}
