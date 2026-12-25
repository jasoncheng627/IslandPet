import SwiftUI

/// One of the pets, drawn in a square of any size.
struct PetView: View {
    var pet: Pet
    var mood: Mood
    /// Thicker lines and no feet, for the small slots of the island.
    var small = false

    private let ink = Color(red: 0.24, green: 0.17, blue: 0.13)
    private var line: CGFloat { small ? 6 : 4 }

    private var skin: Color {
        switch pet {
        case .bun: mood == .jealous ? Color(red: 0.98, green: 0.84, blue: 0.72) : Color(red: 0.98, green: 0.94, blue: 0.84)
        case .bear: Color(red: 0.72, green: 0.50, blue: 0.34)
        case .cat: Color(red: 0.93, green: 0.72, blue: 0.47)
        case .half: Color(red: 0.98, green: 0.96, blue: 0.92)
        }
    }

    var body: some View {
        GeometryReader { box in
            let s = min(box.size.width, box.size.height) / 100
            ZStack {
                if !small { foot(x: 34, s); foot(x: 66, s) }
                figure(s)
                face(s)
                if mood == .jealous, !small { steam(s) }
            }
            .frame(width: 100 * s, height: 100 * s)
            .position(x: box.size.width / 2, y: box.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel("\(pet.rawValue)，\(mood == .happy ? "開心" : mood == .jealous ? "吃醋" : "鬧脾氣")")
    }

    private func outlined<S: Shape>(_ shape: S, _ fill: Color, _ s: CGFloat) -> some View {
        shape.fill(fill).overlay(shape.stroke(ink, style: StrokeStyle(lineWidth: line * s, lineJoin: .round)))
    }

    @ViewBuilder private func figure(_ s: CGFloat) -> some View {
        switch pet {
        case .bun:
            outlined(BunShape(), skin, s)
            PleatShape().stroke(Color(red: 0.80, green: 0.70, blue: 0.54), style: StrokeStyle(lineWidth: (small ? 5 : 3.4) * s, lineCap: .round))
        case .bear:
            ForEach([22.0, 78.0], id: \.self) { x in
                outlined(Circle(), skin, s).frame(width: 27 * s, height: 27 * s).position(x: x * s, y: 26 * s)
            }
            outlined(Ellipse(), skin, s).frame(width: 86 * s, height: 72 * s).position(x: 50 * s, y: 55 * s)
            Ellipse().fill(Color(red: 0.95, green: 0.86, blue: 0.72)).frame(width: 36 * s, height: 25 * s).position(x: 50 * s, y: 73 * s)
        case .cat:
            outlined(EarShape(), skin, s)
            outlined(Ellipse(), skin, s).frame(width: 88 * s, height: 70 * s).position(x: 50 * s, y: 56 * s)
            ForEach([41.0, 50.0, 59.0], id: \.self) { x in
                Capsule().fill(Color(red: 0.78, green: 0.50, blue: 0.28)).frame(width: 4.5 * s, height: 13 * s).position(x: x * s, y: 32 * s)
            }
        case .half:
            outlined(Ellipse(), skin, s).frame(width: 82 * s, height: 82 * s).position(x: 50 * s, y: 50 * s)
            RightHalfShape().fill(Color(red: 0.77, green: 0.42, blue: 0.30))
            NoseShape().stroke(ink, style: StrokeStyle(lineWidth: line * s, lineCap: .round, lineJoin: .round))
        }
    }

    private func foot(x: CGFloat, _ s: CGFloat) -> some View {
        outlined(Ellipse(), skin, s).frame(width: 20 * s, height: 11 * s).position(x: x * s, y: 91 * s)
    }

    private func face(_ s: CGFloat) -> some View {
        ZStack {
            ForEach([-1.0, 1.0], id: \.self) { side in
                eye(side, s)
                Ellipse().fill(Color(red: 0.93, green: 0.58, blue: 0.52).opacity(pet == .half && side > 0 ? 0.45 : 1))
                    .frame(width: 11 * s, height: 6.5 * s).position(x: (50 + side * 29) * s, y: 70 * s)
            }
            if pet == .bear || pet == .cat {
                Ellipse().fill(ink).frame(width: 9 * s, height: 6 * s).position(x: 50 * s, y: 66 * s)
            }
            MouthShape(smile: mood == .happy ? 1 : -1)
                .stroke(ink, style: StrokeStyle(lineWidth: line * s, lineCap: .round))
                .frame(width: 17 * s, height: 7 * s).position(x: 50 * s, y: (pet == .half ? 77 : 75) * s)
        }
    }

    @ViewBuilder private func eye(_ side: Double, _ s: CGFloat) -> some View {
        let x = (50 + side * (pet == .half ? 20 : 17)) * s, y = (pet == .half ? 46 : 57) * s
        if mood == .sulking {
            Capsule().fill(ink).frame(width: 14 * s, height: 4.5 * s).rotationEffect(.degrees(side * -14)).position(x: x, y: y)
        } else {
            ZStack {
                if pet == .half, side > 0 { Circle().fill(.white).frame(width: 19 * s) }
                Ellipse().fill(ink).frame(width: 9 * s, height: 12 * s)
                Circle().fill(.white).frame(width: 3.6 * s).offset(x: 1.4 * s, y: -3 * s)
                if mood == .jealous {
                    Capsule().fill(ink).frame(width: 16 * s, height: 4.5 * s).rotationEffect(.degrees(side * -20)).offset(y: -11 * s)
                }
            }
            .position(x: x, y: y)
        }
    }

    private func steam(_ s: CGFloat) -> some View {
        ForEach([9.0, 91.0], id: \.self) { x in
            Image(systemName: "cloud.fill").font(.system(size: 14 * s)).foregroundStyle(Color(white: 0.82)).position(x: x * s, y: 16 * s)
        }
    }
}

private func point(_ rect: CGRect, _ x: CGFloat, _ y: CGFloat) -> CGPoint {
    CGPoint(x: rect.minX + x / 100 * rect.width, y: rect.minY + y / 100 * rect.height)
}

struct BunShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: point(rect, 42, 24))
        path.addQuadCurve(to: point(rect, 58, 24), control: point(rect, 50, 6))
        path.addCurve(to: point(rect, 93, 70), control1: point(rect, 74, 28), control2: point(rect, 92, 46))
        path.addCurve(to: point(rect, 50, 91), control1: point(rect, 94, 88), control2: point(rect, 74, 91))
        path.addCurve(to: point(rect, 7, 70), control1: point(rect, 26, 91), control2: point(rect, 6, 88))
        path.addCurve(to: point(rect, 42, 24), control1: point(rect, 8, 46), control2: point(rect, 26, 28))
        path.closeSubpath()
        return path
    }
}

struct PleatShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let folds: [[CGFloat]] = [[43, 29, 24, 46, 32, 34], [47, 30, 39, 44, 41, 38], [53, 30, 61, 44, 59, 38], [57, 29, 76, 46, 68, 34]]
        for f in folds {
            path.move(to: point(rect, f[0], f[1]))
            path.addQuadCurve(to: point(rect, f[2], f[3]), control: point(rect, f[4], f[5]))
        }
        return path
    }
}

struct EarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let ears: [[CGFloat]] = [[14, 42, 15, 8, 44, 27], [86, 42, 85, 8, 56, 27]]
        for e in ears {
            path.move(to: point(rect, e[0], e[1]))
            path.addLine(to: point(rect, e[2], e[3]))
            path.addLine(to: point(rect, e[4], e[5]))
            path.closeSubpath()
        }
        return path
    }
}

struct NoseShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: point(rect, 50, 10))
        path.addCurve(to: point(rect, 59, 60), control1: point(rect, 45, 32), control2: point(rect, 50, 46))
        path.addQuadCurve(to: point(rect, 50, 66), control: point(rect, 61, 66))
        return path
    }
}

/// The right side of the round face, up to the line of the nose.
struct RightHalfShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: point(rect, 50, 11))
        path.addCurve(to: point(rect, 59, 60), control1: point(rect, 45, 32), control2: point(rect, 50, 46))
        path.addQuadCurve(to: point(rect, 50, 66), control: point(rect, 61, 66))
        path.addLine(to: point(rect, 50, 89))
        path.addArc(center: point(rect, 50, 50), radius: 0.39 * rect.width, startAngle: .degrees(90), endAngle: .degrees(-90), clockwise: true)
        path.closeSubpath()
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
