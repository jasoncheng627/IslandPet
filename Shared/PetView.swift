import SwiftUI

/// Where the face sits, in a box of 100.
private struct FaceSpot {
    var eyeY = 57.0, eyeGap = 17.0, mouthY = 75.0, cheekY = 70.0, cheekGap = 29.0
    var nose = Nose.none
    /// The top of the head, for a hat.
    var top = 19.0
    enum Nose { case none, dot, beak }
}

/// One of the pets, drawn in a square of any size.
struct PetView: View {
    var pet: Pet
    var mood: Mood
    var hat: Hat = .none
    /// Only a picture has more than one happy face.
    var pose: Pose = .idle
    /// Thicker lines and no feet, for the small slots of the island.
    var small = false

    private let ink = Color(red: 0.24, green: 0.17, blue: 0.13)
    private let orange = Color(red: 0.93, green: 0.58, blue: 0.24)
    private var line: CGFloat { small ? 6 : 4 }

    private var skin: Color {
        switch pet {
        case .bun: mood == .jealous ? Color(red: 0.98, green: 0.84, blue: 0.72) : Color(red: 0.98, green: 0.94, blue: 0.84)
        case .bear: Color(red: 0.72, green: 0.50, blue: 0.34)
        case .cat: Color(red: 0.93, green: 0.72, blue: 0.47)
        case .half, .panda, .ghost, .onigiri: Color(red: 0.98, green: 0.96, blue: 0.92)
        case .rabbit: Color(red: 0.97, green: 0.87, blue: 0.86)
        case .frog: Color(red: 0.58, green: 0.75, blue: 0.45)
        case .penguin: Color(red: 0.36, green: 0.45, blue: 0.62)
        case .chick: Color(red: 0.98, green: 0.84, blue: 0.43)
        case .boba: Color(red: 0.86, green: 0.70, blue: 0.55)
        case .toast: Color(red: 0.98, green: 0.88, blue: 0.68)
        case .claudia, .whale, .dragon, .imp: .white
        }
    }

    private var spot: FaceSpot {
        switch pet {
        case .bun: FaceSpot(top: 18)
        case .bear: FaceSpot(nose: .dot)
        case .cat: FaceSpot(nose: .dot, top: 22)
        case .half: FaceSpot(eyeY: 46, eyeGap: 20, mouthY: 77, top: 10)
        case .rabbit: FaceSpot(nose: .dot, top: 27)
        case .panda: FaceSpot(nose: .dot)
        case .frog: FaceSpot(eyeY: 30, eyeGap: 21, mouthY: 66, cheekY: 62, cheekGap: 32, top: 26)
        case .penguin: FaceSpot(eyeY: 47, eyeGap: 13, mouthY: 72, cheekY: 62, cheekGap: 21, nose: .beak, top: 11)
        case .chick: FaceSpot(eyeY: 50, eyeGap: 17, mouthY: 75, cheekY: 64, nose: .beak, top: 15)
        case .ghost: FaceSpot(eyeY: 44, eyeGap: 14, mouthY: 62, cheekY: 57, cheekGap: 25, top: 9)
        case .onigiri: FaceSpot(eyeY: 53, eyeGap: 14, mouthY: 67, cheekY: 65, cheekGap: 27, top: 10)
        case .boba: FaceSpot(eyeY: 48, eyeGap: 13, mouthY: 62, cheekY: 59, cheekGap: 21, top: 20)
        case .toast: FaceSpot(eyeY: 52, eyeGap: 16, mouthY: 69, cheekY: 66, cheekGap: 23, top: 14)
        case .claudia, .whale, .dragon, .imp: FaceSpot()
        }
    }

    private func picture(_ start: String, _ side: CGFloat) -> String {
        if small { return start + (mood == .happy ? "-face-happy" : mood == .jealous ? "-face-mad" : "-face-sulk") }
        let face: String
        switch (mood, pose) {
        case (.sulking, _): face = "sulk"
        case (.jealous, _): face = "mad"
        case (_, .love): face = "love"
        case (_, .snack), (_, .bite): face = "happy"
        case (_, .squash), (_, .left), (_, .right): face = "wow"
        case (_, .stretch): face = "happy"
        default: face = "calm"
        }
        // the large ones are only in the app; an island's pictures must stay small
        return "\(start)-\(face)" + (side > 80 ? "-large" : "")
    }

    var body: some View {
        if let start = pet.picture {
            GeometryReader { box in
                Image(picture(start, min(box.size.width, box.size.height))).resizable().scaledToFit().frame(width: box.size.width, height: box.size.height)
            }
            .aspectRatio(1, contentMode: .fit)
            .accessibilityElement()
            .accessibilityLabel(Text(verbatim: pet.rawValue))
        } else {
            drawn
        }
    }

    private var drawn: some View {
        GeometryReader { box in
            let s = min(box.size.width, box.size.height) / 100
            ZStack {
                if !small, pet != .ghost { foot(x: 34, s); foot(x: 66, s) }
                figure(s)
                face(s)
                if hat != .none { HatView(hat: hat, s: s, top: spot.top, eyeY: spot.eyeY, eyeGap: spot.eyeGap) }
                if mood == .jealous, !small { steam(s) }
            }
            .frame(width: 100 * s, height: 100 * s)
            .position(x: box.size.width / 2, y: box.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: pet.rawValue))
    }

    private func outlined<S: Shape>(_ shape: S, _ fill: Color, _ s: CGFloat) -> some View {
        shape.fill(fill).overlay(shape.stroke(ink, style: StrokeStyle(lineWidth: line * s, lineJoin: .round)))
    }

    private func oval(_ fill: Color, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ s: CGFloat) -> some View {
        outlined(Ellipse(), fill, s).frame(width: w * s, height: h * s).position(x: x * s, y: y * s)
    }

    private func patch(_ fill: Color, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ s: CGFloat) -> some View {
        Ellipse().fill(fill).frame(width: w * s, height: h * s).position(x: x * s, y: y * s)
    }

    @ViewBuilder private func figure(_ s: CGFloat) -> some View {
        switch pet {
        case .bun, .bear, .cat, .half: firstFour(s)
        case .rabbit, .panda, .frog, .penguin, .chick: animals(s)
        default: snacks(s)
        }
    }

    @ViewBuilder private func firstFour(_ s: CGFloat) -> some View {
        switch pet {
        case .bun:
            outlined(BunShape(), skin, s)
            PleatShape().stroke(Color(red: 0.80, green: 0.70, blue: 0.54), style: StrokeStyle(lineWidth: (small ? 5 : 3.4) * s, lineCap: .round))
        case .bear:
            oval(skin, 22, 26, 27, 27, s); oval(skin, 78, 26, 27, 27, s)
            oval(skin, 50, 55, 86, 72, s)
            patch(Color(red: 0.95, green: 0.86, blue: 0.72), 50, 73, 36, 25, s)
        case .cat:
            outlined(EarShape(), skin, s)
            oval(skin, 50, 56, 88, 70, s)
            ForEach([41.0, 50.0, 59.0], id: \.self) { x in
                Capsule().fill(Color(red: 0.78, green: 0.50, blue: 0.28)).frame(width: 4.5 * s, height: 13 * s).position(x: x * s, y: 32 * s)
            }
        default:
            oval(skin, 50, 50, 82, 82, s)
            RightHalfShape().fill(Color(red: 0.77, green: 0.42, blue: 0.30))
            NoseShape().stroke(ink, style: StrokeStyle(lineWidth: line * s, lineCap: .round, lineJoin: .round))
        }
    }

    @ViewBuilder private func animals(_ s: CGFloat) -> some View {
        switch pet {
        case .rabbit:
            ForEach([-1.0, 1.0], id: \.self) { side in
                ZStack {
                    outlined(Capsule(), skin, s).frame(width: 19 * s, height: 50 * s)
                    Capsule().fill(Color(red: 0.91, green: 0.63, blue: 0.62)).frame(width: 7 * s, height: 30 * s)
                }
                .rotationEffect(.degrees(side * (mood == .happy ? 8 : 26))).position(x: (50 + side * (mood == .happy ? 17 : 23)) * s, y: (mood == .happy ? 24 : 27) * s)
            }
            oval(skin, 50, 59, 86, 65, s)
        case .panda:
            oval(ink, 21, 27, 24, 24, s); oval(ink, 79, 27, 24, 24, s)
            oval(skin, 50, 55, 86, 72, s)
            patch(Color(red: 0.48, green: 0.43, blue: 0.42), 32, 57, 23, 25, s); patch(Color(red: 0.48, green: 0.43, blue: 0.42), 68, 57, 23, 25, s)
        case .frog:
            oval(skin, 50, 60, 90, 63, s)
            oval(skin, 29, 30, 28, 28, s); oval(skin, 71, 30, 28, 28, s)
            patch(skin, 50, 50, 60, 26, s)
            patch(.white, 29, 30, 18, 18, s); patch(.white, 71, 30, 18, 18, s)
        case .penguin:
            oval(skin, 9, 60, 17, 34, s); oval(skin, 91, 60, 17, 34, s)
            oval(skin, 50, 51, 80, 80, s)
            patch(Color(red: 0.98, green: 0.96, blue: 0.92), 50, 58, 60, 60, s)
        default:
            ForEach([-22.0, 0.0, 22.0], id: \.self) { turn in
                Capsule().fill(ink).frame(width: 4 * s, height: 15 * s).offset(y: -9 * s).rotationEffect(.degrees(turn)).position(x: 50 * s, y: 18 * s)
            }
            oval(skin, 50, 53, 82, 76, s)
        }
    }

    @ViewBuilder private func snacks(_ s: CGFloat) -> some View {
        switch pet {
        case .ghost:
            outlined(GhostShape(), skin, s)
        case .onigiri:
            outlined(RiceShape(), skin, s)
            RoundedRectangle(cornerRadius: 3 * s).fill(Color(red: 0.20, green: 0.26, blue: 0.22)).frame(width: 34 * s, height: 15 * s).position(x: 50 * s, y: 82 * s)
        case .boba:
            Capsule().fill(Color(red: 0.85, green: 0.45, blue: 0.40)).frame(width: 9 * s, height: 34 * s).rotationEffect(.degrees(12)).position(x: 62 * s, y: 13 * s)
            outlined(CupShape(), skin, s)
            ForEach([(34.0, 82.0), (45.0, 84.0), (56.0, 82.0), (66.0, 83.0), (39.0, 74.0), (61.0, 74.0), (50.0, 75.0)], id: \.0) { x, y in
                Circle().fill(ink).frame(width: 8 * s).position(x: x * s, y: y * s)
            }
            outlined(Capsule(), Color(red: 0.98, green: 0.96, blue: 0.92), s).frame(width: 78 * s, height: 12 * s).position(x: 50 * s, y: 27 * s)
        default:
            outlined(BreadShape(), Color(red: 0.78, green: 0.53, blue: 0.30), s)
            BreadShape().fill(skin).scaleEffect(0.84).offset(y: 1 * s)
        }
    }

    private func foot(x: CGFloat, _ s: CGFloat) -> some View {
        oval(pet == .penguin || pet == .chick ? orange : pet == .boba || pet == .toast || pet == .onigiri ? Color(red: 0.98, green: 0.94, blue: 0.84) : skin, x, 91, 20, 11, s)
    }

    private func face(_ s: CGFloat) -> some View {
        let f = spot
        return ZStack {
            ForEach([-1.0, 1.0], id: \.self) { side in
                eye(side, f, s)
                Ellipse().fill(Color(red: 0.93, green: 0.58, blue: 0.52).opacity(pet == .half && side > 0 ? 0.45 : 1))
                    .frame(width: 11 * s, height: 6.5 * s).position(x: (50 + side * f.cheekGap) * s, y: f.cheekY * s)
            }
            if f.nose == .dot { Ellipse().fill(ink).frame(width: 9 * s, height: 6 * s).position(x: 50 * s, y: 66 * s) }
            if f.nose == .beak { BeakShape().fill(orange).overlay(BeakShape().stroke(ink, lineWidth: line * 0.7 * s)).frame(width: 17 * s, height: 11 * s).position(x: 50 * s, y: (f.eyeY + 13) * s) }
            MouthShape(smile: mood == .happy ? 1 : -1)
                .stroke(ink, style: StrokeStyle(lineWidth: line * s, lineCap: .round))
                .frame(width: (pet == .frog ? 34 : f.nose == .beak ? 11 : 17) * s, height: (f.nose == .beak ? 4 : 7) * s).position(x: 50 * s, y: f.mouthY * s)
        }
    }

    @ViewBuilder private func eye(_ side: Double, _ f: FaceSpot, _ s: CGFloat) -> some View {
        let x = (50 + side * f.eyeGap) * s, y = f.eyeY * s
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
        ForEach([7.0, 93.0], id: \.self) { x in
            Image(systemName: "cloud.fill").font(.system(size: 14 * s)).foregroundStyle(Color(white: 0.86)).position(x: x * s, y: 14 * s)
        }
    }
}

struct HatView: View {
    var hat: Hat
    var s: CGFloat
    var top: Double
    var eyeY: Double
    var eyeGap: Double
    private let ink = Color(red: 0.24, green: 0.17, blue: 0.13)
    private let red = Color(red: 0.82, green: 0.30, blue: 0.26)

    var body: some View {
        switch hat {
        case .none: EmptyView()
        case .santa:
            ZStack {
                TriangleShape(lean: 0.72).fill(red).overlay(TriangleShape(lean: 0.72).stroke(ink, style: StrokeStyle(lineWidth: 3.4 * s, lineJoin: .round))).frame(width: 42 * s, height: 26 * s).offset(y: -13 * s)
                Circle().fill(.white).overlay(Circle().stroke(ink, lineWidth: 3 * s)).frame(width: 11 * s).offset(x: 10 * s, y: -27 * s)
                Capsule().fill(.white).overlay(Capsule().stroke(ink, lineWidth: 3 * s)).frame(width: 50 * s, height: 11 * s)
            }
            .position(x: 50 * s, y: (top + 4) * s)
        case .crown:
            CrownShape().fill(Color(red: 0.97, green: 0.78, blue: 0.30)).overlay(CrownShape().stroke(ink, style: StrokeStyle(lineWidth: 3.4 * s, lineJoin: .round)))
                .frame(width: 38 * s, height: 21 * s).position(x: 50 * s, y: (top - 4) * s)
        case .party:
            TriangleShape(lean: 0.5).fill(Color(red: 0.44, green: 0.60, blue: 0.85)).overlay(TriangleShape(lean: 0.5).stroke(ink, style: StrokeStyle(lineWidth: 3.4 * s, lineJoin: .round)))
                .frame(width: 28 * s, height: 30 * s).position(x: 50 * s, y: (top - 9) * s)
            Circle().fill(Color(red: 0.97, green: 0.78, blue: 0.30)).overlay(Circle().stroke(ink, lineWidth: 2.6 * s)).frame(width: 10 * s).position(x: 50 * s, y: (top - 24) * s)
        case .bow:
            ZStack {
                ForEach([-1.0, 1.0], id: \.self) { side in
                    TriangleShape(lean: 0.5).fill(red).overlay(TriangleShape(lean: 0.5).stroke(ink, style: StrokeStyle(lineWidth: 3.2 * s, lineJoin: .round)))
                        .frame(width: 17 * s, height: 17 * s).rotationEffect(.degrees(side * -90)).offset(x: side * 9 * s)
                }
                Circle().fill(red).overlay(Circle().stroke(ink, lineWidth: 3 * s)).frame(width: 10 * s)
            }
            .rotationEffect(.degrees(14)).position(x: 70 * s, y: (top + 5) * s)
        case .shades:
            ZStack {
                Capsule().fill(ink).frame(width: (eyeGap * 2 + 8) * s, height: 4 * s).offset(y: -4 * s)
                ForEach([-1.0, 1.0], id: \.self) { side in
                    RoundedRectangle(cornerRadius: 6 * s).fill(ink).frame(width: 22 * s, height: 15 * s).offset(x: side * eyeGap * s)
                    Capsule().fill(.white.opacity(0.7)).frame(width: 8 * s, height: 2.6 * s).rotationEffect(.degrees(-28)).offset(x: (side * eyeGap - 3) * s, y: -2 * s)
                }
            }
            .position(x: 50 * s, y: eyeY * s)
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

struct GhostShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: point(rect, 14, 88))
        path.addLine(to: point(rect, 14, 46))
        path.addCurve(to: point(rect, 86, 46), control1: point(rect, 14, -4), control2: point(rect, 86, -4))
        path.addLine(to: point(rect, 86, 88))
        path.addQuadCurve(to: point(rect, 68, 84), control: point(rect, 78, 98))
        path.addQuadCurve(to: point(rect, 50, 84), control: point(rect, 59, 98))
        path.addQuadCurve(to: point(rect, 32, 84), control: point(rect, 41, 98))
        path.addQuadCurve(to: point(rect, 14, 88), control: point(rect, 22, 98))
        path.closeSubpath()
        return path
    }
}

struct RiceShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: point(rect, 38, 17))
        path.addQuadCurve(to: point(rect, 62, 17), control: point(rect, 50, 3))
        path.addLine(to: point(rect, 91, 70))
        path.addQuadCurve(to: point(rect, 78, 90), control: point(rect, 99, 89))
        path.addLine(to: point(rect, 22, 90))
        path.addQuadCurve(to: point(rect, 9, 70), control: point(rect, 1, 89))
        path.closeSubpath()
        return path
    }
}

struct CupShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: point(rect, 16, 28))
        path.addLine(to: point(rect, 84, 28))
        path.addLine(to: point(rect, 76, 84))
        path.addQuadCurve(to: point(rect, 68, 91), control: point(rect, 75, 91))
        path.addLine(to: point(rect, 32, 91))
        path.addQuadCurve(to: point(rect, 24, 84), control: point(rect, 25, 91))
        path.closeSubpath()
        return path
    }
}

struct BreadShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: point(rect, 18, 46))
        path.addCurve(to: point(rect, 32, 12), control1: point(rect, 0, 36), control2: point(rect, 8, 12))
        path.addLine(to: point(rect, 68, 12))
        path.addCurve(to: point(rect, 82, 46), control1: point(rect, 92, 12), control2: point(rect, 100, 36))
        path.addLine(to: point(rect, 82, 82))
        path.addQuadCurve(to: point(rect, 74, 90), control: point(rect, 82, 90))
        path.addLine(to: point(rect, 26, 90))
        path.addQuadCurve(to: point(rect, 18, 82), control: point(rect, 18, 90))
        path.closeSubpath()
        return path
    }
}

struct BeakShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: point(rect, 0, 20))
        path.addQuadCurve(to: point(rect, 100, 20), control: point(rect, 50, -20))
        path.addLine(to: point(rect, 50, 100))
        path.closeSubpath()
        return path
    }
}

struct CrownShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let corners: [[CGFloat]] = [[6, 100], [0, 18], [28, 52], [50, 0], [72, 52], [100, 18], [94, 100]]
        path.move(to: point(rect, corners[0][0], corners[0][1]))
        for c in corners.dropFirst() { path.addLine(to: point(rect, c[0], c[1])) }
        path.closeSubpath()
        return path
    }
}

struct TriangleShape: Shape {
    /// Where the tip is, from 0 on the left to 1 on the right.
    var lean: CGFloat
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + lean * rect.width, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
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
