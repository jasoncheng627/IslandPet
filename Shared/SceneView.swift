import AppIntents
import SwiftUI

/// The opened island: a small stage with the pet, the weather on the left, its words on the right, and two buttons.
struct SceneView: View {
    var state: PetAttributes.ContentState

    private let clay = Color(red: 0.77, green: 0.42, blue: 0.30)
    private var l: Lang { state.lang }

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                BackdropView(place: state.backdrop.place(sky: state.sky, night: state.night), compact: true)
                PetStage(state: state, size: 50).offset(x: -20, y: 9)
                HStack(alignment: .top) {
                    weather
                    Spacer(minLength: 0)
                    words
                }
                .padding(6)
                .frame(maxHeight: .infinity, alignment: .top)
            }
            .frame(height: 69)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            HStack(spacing: 8) {
                if state.mood == .happy {
                    Button(intent: FeedIntent()) { label(l("餵一口", "Feed")) }.background(clay, in: Capsule())
                    Button(intent: PokeIntent()) { label(l("戳一下", "Poke")) }.background(Color(white: 0.24), in: Capsule())
                } else {
                    Button(intent: ComfortIntent()) { label(l("哄哄他", "Cheer up")) }.background(clay, in: Capsule())
                    Button(intent: IgnoreIntent()) { label(l("不管他", "Ignore")) }.background(Color(white: 0.24), in: Capsule())
                }
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(.white)
    }

    private func label(_ text: String) -> some View {
        Text(verbatim: text).font(.system(size: 15, weight: .bold)).frame(maxWidth: .infinity).frame(height: 30).contentShape(Capsule())
    }

    @ViewBuilder private var weather: some View {
        if !state.temperature.isEmpty {
            HStack(spacing: 3) {
                Image(systemName: state.sky.icon(night: state.night)).font(.system(size: 10))
                Text(verbatim: "\(state.city) \(state.temperature)").font(.system(size: 11, weight: .bold)).lineLimit(1)
            }
            .padding(.horizontal, 7).padding(.vertical, 3)
            .background(.black.opacity(0.6), in: Capsule())
            .frame(maxWidth: 118, alignment: .leading)
        }
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: state.line).font(.system(size: 12, weight: .bold)).lineLimit(2).minimumScaleFactor(0.8).fixedSize(horizontal: false, vertical: true)
            if let since = state.awaySince {
                HStack(spacing: 4) {
                    Text(verbatim: state.rival).font(.system(size: 10)).lineLimit(1).opacity(0.8)
                    AwayTimer(since: since).font(.system(size: 13, weight: .heavy))
                }
            } else {
                HStack(spacing: 3) {
                    Image(systemName: "heart.fill").font(.system(size: 10)).foregroundStyle(Color(red: 1.00, green: 0.55, blue: 0.52))
                    Text(verbatim: "\(state.hearts)").font(.system(size: 12, weight: .heavy)).contentTransition(.numericText())
                    Text(verbatim: Bond.name(state.hearts, l)).font(.system(size: 10)).lineLimit(1).opacity(0.8)
                }
            }
        }
        .padding(.horizontal, 8).padding(.vertical, 5)
        .frame(width: 112, alignment: .leading)
        .background(.black.opacity(0.72), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
    }
}

/// The pet with what happens around it in one pose.
struct PetStage: View {
    var state: PetAttributes.ContentState
    var size: CGFloat

    private var shape: (x: CGFloat, y: CGFloat, turn: Double, lift: CGFloat) {
        switch state.pose {
        case .idle, .snack: (1, 1, 0, 0)
        case .bite: (1.05, 0.95, 0, 0)
        case .squash: (1.16, 0.80, 0, 0)
        case .stretch: (0.90, 1.14, 0, -0.06)
        case .left: (1, 1, -12, 0)
        case .right: (1, 1, 12, 0)
        case .love: (1.06, 1.06, 0, -0.08)
        }
    }

    /// People are taller than round pets, so they get a little more room.
    private var figure: CGFloat { state.pet.picture == nil ? size : size * 1.18 }

    var body: some View {
        ZStack {
            Ellipse().fill(.black.opacity(0.18)).frame(width: size * 0.8, height: size * 0.1).offset(y: size * 0.45)
            PetView(pet: state.pet, mood: state.mood, hat: state.hat, pose: state.pose)
                .frame(width: figure, height: figure)
                .frame(width: size, height: size, alignment: .bottom)
                .scaleEffect(x: shape.x, y: shape.y, anchor: .bottom)
                .rotationEffect(.degrees(shape.turn), anchor: .bottom)
                .offset(y: shape.lift * size)
            if state.pose == .snack || state.pose == .bite {
                Text(verbatim: state.snack).font(.system(size: size * (state.pose == .bite ? 0.22 : 0.34)))
                    .offset(x: size * (state.pose == .bite ? 0.12 : 0.62), y: size * (state.pose == .bite ? 0.22 : -0.08))
                    .transition(.scale.combined(with: .opacity))
            }
            if state.pose == .love {
                ForEach([-0.48, 0.02, 0.50], id: \.self) { x in
                    Image(systemName: "heart.fill").font(.system(size: size * (x == 0.02 ? 0.20 : 0.15))).foregroundStyle(Color(red: 0.93, green: 0.36, blue: 0.40))
                        .offset(x: size * x, y: size * (x == 0.02 ? -0.62 : -0.36))
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .animation(.spring(duration: 0.28, bounce: 0.45), value: state.pose)
    }
}

/// Counts up by itself; the system draws it.
struct AwayTimer: View {
    var since: Date
    var body: some View {
        Text(timerInterval: since...since.addingTimeInterval(PetAttributes.longestVisit), countsDown: false)
            .monospacedDigit().foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.40))
    }
}
