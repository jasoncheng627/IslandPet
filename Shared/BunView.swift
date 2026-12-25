import SwiftUI

/// The soup dumpling, drawn in a square of any size.
struct BunView: View {
    var mood: Mood
    /// Without arms, feet and pleats' detail, for the small slots of the island.
    var small = false

    private let ink = Color(red: 0.24, green: 0.17, blue: 0.13)
    private let skin = Color(red: 0.98, green: 0.94, blue: 0.84)
    private let fold = Color(red: 0.80, green: 0.70, blue: 0.54)

    var body: some View {
        GeometryReader { box in
            let s = min(box.size.width, box.size.height) / 100
            ZStack {
                if !small {
                    foot(x: 34, s: s)
                    foot(x: 66, s: s)
                }
                BunShape().fill(mood == .jealous ? Color(red: 0.98, green: 0.84, blue: 0.72) : skin)
                BunShape().stroke(ink, style: StrokeStyle(lineWidth: (small ? 6 : 4) * s, lineJoin: .round))
                PleatShape().stroke(fold, style: StrokeStyle(lineWidth: (small ? 5 : 3.4) * s, lineCap: .round))
                face(s)
                if mood == .jealous, !small { steam(s) }
            }
            .frame(width: 100 * s, height: 100 * s)
            .position(x: box.size.width / 2, y: box.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityLabel(label)
    }

    private var label: String {
        switch mood {
        case .happy: "開心的小籠包"
        case .jealous: "吃醋的小籠包"
        case .sulking: "鬧脾氣的小籠包"
        case .sleepy: "想睡的小籠包"
        }
    }

    private func foot(x: CGFloat, s: CGFloat) -> some View {
        Ellipse().fill(skin).overlay(Ellipse().stroke(ink, lineWidth: 4 * s))
            .frame(width: 20 * s, height: 11 * s).position(x: x * s, y: 92 * s)
    }

    private func face(_ s: CGFloat) -> some View {
        ZStack {
            ForEach([-1.0, 1.0], id: \.self) { side in
                eye(side, s)
                Ellipse().fill(Color(red: 0.93, green: 0.62, blue: 0.56))
                    .frame(width: 12 * s, height: 7 * s).position(x: (50 + side * 28) * s, y: 71 * s)
            }
            MouthShape(smile: mood == .happy ? 1 : mood == .sleepy ? 0.2 : -1)
                .stroke(ink, style: StrokeStyle(lineWidth: (small ? 6 : 4) * s, lineCap: .round))
                .frame(width: 17 * s, height: 8 * s).position(x: 50 * s, y: 74 * s)
        }
    }

    @ViewBuilder private func eye(_ side: Double, _ s: CGFloat) -> some View {
        let x = (50 + side * 16) * s, y = 60 * s
        switch mood {
        case .sleepy, .sulking:
            Capsule().fill(ink).frame(width: 13 * s, height: 4 * s)
                .rotationEffect(.degrees(mood == .sulking ? side * -14 : 0)).position(x: x, y: y)
        default:
            ZStack {
                Ellipse().fill(ink).frame(width: 9 * s, height: 13 * s)
                Circle().fill(.white).frame(width: 3.6 * s).offset(x: 1.4 * s, y: -3 * s)
                if mood == .jealous {
                    Capsule().fill(ink).frame(width: 15 * s, height: 4 * s)
                        .rotationEffect(.degrees(side * -20)).offset(y: -12 * s)
                }
            }
            .position(x: x, y: y)
        }
    }

    private func steam(_ s: CGFloat) -> some View {
        ForEach([20.0, 80.0], id: \.self) { x in
            Image(systemName: "cloud.fill").font(.system(size: 14 * s)).foregroundStyle(.white.opacity(0.85))
                .position(x: x * s, y: 22 * s)
        }
    }
}

struct BunShape: Shape {
    func path(in rect: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x / 100 * rect.width, y: rect.minY + y / 100 * rect.height) }
        var path = Path()
        path.move(to: p(42, 24))
        path.addQuadCurve(to: p(58, 24), control: p(50, 6))
        path.addCurve(to: p(93, 70), control1: p(74, 28), control2: p(92, 46))
        path.addCurve(to: p(50, 91), control1: p(94, 88), control2: p(74, 91))
        path.addCurve(to: p(7, 70), control1: p(26, 91), control2: p(6, 88))
        path.addCurve(to: p(42, 24), control1: p(8, 46), control2: p(26, 28))
        path.closeSubpath()
        return path
    }
}

struct PleatShape: Shape {
    func path(in rect: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x / 100 * rect.width, y: rect.minY + y / 100 * rect.height) }
        var path = Path()
        for (from, to, bend) in [((43, 29), (24, 46), (32, 34)), ((47, 30), (39, 46), (41, 38)), ((53, 30), (61, 46), (59, 38)), ((57, 29), (76, 46), (68, 34))] as [((CGFloat, CGFloat), (CGFloat, CGFloat), (CGFloat, CGFloat))] {
            path.move(to: p(from.0, from.1))
            path.addQuadCurve(to: p(to.0, to.1), control: p(bend.0, bend.1))
        }
        return path
    }
}

struct MouthShape: Shape {
    /// 1 is a smile, -1 a pout.
    var smile: CGFloat
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let y = smile > 0 ? rect.minY : rect.maxY
        path.move(to: CGPoint(x: rect.minX, y: y))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: y), control: CGPoint(x: rect.midX, y: y + smile * rect.height * 1.8))
        return path
    }
}
