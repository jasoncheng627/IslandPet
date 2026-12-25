import SwiftUI

/// The place behind the pet: a sky, a ground and a few things standing in it. It fills any wide box.
struct BackdropView: View {
    var place: Backdrop
    /// On the island: the things keep clear of the weather, the pet and the words.
    var compact = false

    private struct Thing: Identifiable {
        var id: Int
        var icon: String
        var x: Double
        var y: Double
        var size: Double
        var color: Color
    }

    private var sky: [Color] {
        switch place {
        case .auto, .room: [Color(red: 0.93, green: 0.82, blue: 0.68), Color(red: 0.88, green: 0.73, blue: 0.57)]
        case .night: [Color(red: 0.10, green: 0.13, blue: 0.30), Color(red: 0.24, green: 0.27, blue: 0.50)]
        case .beach: [Color(red: 0.47, green: 0.76, blue: 0.90), Color(red: 0.80, green: 0.92, blue: 0.94)]
        case .forest: [Color(red: 0.64, green: 0.82, blue: 0.74), Color(red: 0.84, green: 0.91, blue: 0.78)]
        case .city: [Color(red: 0.42, green: 0.36, blue: 0.58), Color(red: 0.94, green: 0.62, blue: 0.48)]
        case .snow: [Color(red: 0.62, green: 0.75, blue: 0.88), Color(red: 0.86, green: 0.92, blue: 0.97)]
        case .cafe: [Color(red: 0.45, green: 0.31, blue: 0.24), Color(red: 0.60, green: 0.43, blue: 0.32)]
        case .space: [Color(red: 0.05, green: 0.04, blue: 0.14), Color(red: 0.26, green: 0.14, blue: 0.40)]
        case .spa: [Color(red: 0.34, green: 0.45, blue: 0.55), Color(red: 0.58, green: 0.72, blue: 0.74)]
        case .party: [Color(red: 0.90, green: 0.58, blue: 0.64), Color(red: 0.96, green: 0.77, blue: 0.68)]
        }
    }

    private var ground: Color {
        switch place {
        case .auto, .room: Color(red: 0.66, green: 0.45, blue: 0.32)
        case .night: Color(red: 0.13, green: 0.19, blue: 0.27)
        case .beach: Color(red: 0.95, green: 0.85, blue: 0.63)
        case .forest: Color(red: 0.40, green: 0.58, blue: 0.38)
        case .city: Color(red: 0.24, green: 0.22, blue: 0.34)
        case .snow: Color(red: 0.97, green: 0.98, blue: 1.00)
        case .cafe: Color(red: 0.30, green: 0.20, blue: 0.16)
        case .space: Color(red: 0.48, green: 0.42, blue: 0.60)
        case .spa: Color(red: 0.45, green: 0.74, blue: 0.78)
        case .party: Color(red: 0.77, green: 0.42, blue: 0.47)
        }
    }

    private var things: [Thing] {
        let cream = Color(red: 0.99, green: 0.95, blue: 0.84), yellow = Color(red: 0.99, green: 0.84, blue: 0.42), green = Color(red: 0.28, green: 0.47, blue: 0.32), red = Color(red: 0.84, green: 0.37, blue: 0.30), blue = Color(red: 0.34, green: 0.50, blue: 0.74)
        let list: [(String, Double, Double, Double, Color)]
        switch place {
        case .auto, .room: list = [("photo.artframe", 0.30, 0.28, 0.24, Color(red: 0.52, green: 0.34, blue: 0.24)), ("lamp.floor.fill", 0.24, 0.62, 0.50, red), ("books.vertical.fill", 0.64, 0.70, 0.28, blue)]
        case .night: list = [("moon.fill", 0.30, 0.25, 0.26, yellow), ("sparkles", 0.62, 0.26, 0.22, cream), ("star.fill", 0.42, 0.14, 0.09, cream), ("star.fill", 0.72, 0.50, 0.08, cream), ("star.fill", 0.24, 0.55, 0.08, cream), ("house.fill", 0.26, 0.74, 0.24, Color(red: 0.42, green: 0.36, blue: 0.46))]
        case .beach: list = [("sun.max.fill", 0.62, 0.24, 0.28, yellow), ("beach.umbrella.fill", 0.27, 0.62, 0.48, red), ("sailboat.fill", 0.70, 0.55, 0.22, .white), ("cloud.fill", 0.40, 0.18, 0.16, .white)]
        case .forest: list = [("tree.fill", 0.25, 0.55, 0.60, green), ("tree.fill", 0.33, 0.64, 0.40, Color(red: 0.36, green: 0.56, blue: 0.36)), ("tree.fill", 0.68, 0.57, 0.54, green), ("bird.fill", 0.58, 0.20, 0.16, blue), ("cloud.fill", 0.40, 0.15, 0.15, .white)]
        case .city: list = [("building.2.fill", 0.26, 0.56, 0.52, Color(red: 0.30, green: 0.27, blue: 0.44)), ("building.fill", 0.65, 0.54, 0.54, Color(red: 0.35, green: 0.30, blue: 0.48)), ("building.2.fill", 0.75, 0.62, 0.38, Color(red: 0.28, green: 0.25, blue: 0.40)), ("airplane", 0.41, 0.17, 0.14, cream)]
        case .snow: list = [("mountain.2.fill", 0.28, 0.56, 0.46, Color(red: 0.50, green: 0.62, blue: 0.76)), ("snowflake", 0.40, 0.18, 0.16, .white), ("snowflake", 0.64, 0.26, 0.20, .white), ("snowflake", 0.22, 0.20, 0.13, .white), ("tree.fill", 0.68, 0.62, 0.42, green)]
        case .cafe: list = [("lamp.ceiling.fill", 0.29, 0.18, 0.30, yellow), ("lamp.ceiling.fill", 0.63, 0.18, 0.30, yellow), ("cup.and.saucer.fill", 0.66, 0.68, 0.32, cream), ("menucard.fill", 0.26, 0.62, 0.30, Color(red: 0.84, green: 0.70, blue: 0.52))]
        case .space: list = [("globe.asia.australia.fill", 0.28, 0.32, 0.34, Color(red: 0.46, green: 0.68, blue: 0.86)), ("star.fill", 0.62, 0.18, 0.10, cream), ("star.fill", 0.70, 0.44, 0.08, cream), ("star.fill", 0.40, 0.14, 0.07, cream), ("star.fill", 0.22, 0.62, 0.07, cream), ("sparkles", 0.64, 0.58, 0.16, yellow)]
        case .spa: list = [("humidity.fill", 0.29, 0.34, 0.28, .white.opacity(0.75)), ("humidity.fill", 0.63, 0.30, 0.24, .white.opacity(0.75)), ("leaf.fill", 0.24, 0.70, 0.22, green), ("oval.fill", 0.70, 0.78, 0.28, Color(red: 0.42, green: 0.44, blue: 0.48))]
        case .party: list = [("balloon.2.fill", 0.28, 0.42, 0.50, red), ("party.popper.fill", 0.65, 0.34, 0.28, yellow), ("gift.fill", 0.67, 0.72, 0.28, blue), ("sparkle", 0.41, 0.17, 0.13, .white)]
        }
        return list.enumerated().map { Thing(id: $0.offset, icon: $0.element.0, x: $0.element.1, y: $0.element.2, size: $0.element.3, color: $0.element.4) }
    }

    private func clear(_ all: [Thing]) -> [Thing] {
        func put(_ thing: Thing?, _ x: Double, _ y: Double, _ most: Double) -> Thing? {
            guard var thing else { return nil }
            thing.x = x; thing.y = y; thing.size = min(thing.size, most)
            return thing
        }
        let left = all.filter { $0.x < 0.36 }, right = all.filter { $0.x > 0.5 }
        return [put(left.first { $0.y >= 0.4 }, 0.17, 0.66, 0.46), put(left.first { $0.y < 0.4 }, 0.31, 0.32, 0.26),
                put(right.first { $0.y >= 0.5 }, 0.585, 0.68, 0.36), put(right.first { $0.y < 0.5 }, 0.585, 0.24, 0.26)].compactMap { $0 }
    }

    var body: some View {
        GeometryReader { box in
            let w = box.size.width, h = box.size.height
            ZStack {
                LinearGradient(colors: sky, startPoint: .top, endPoint: .bottom)
                Ellipse().fill(ground).frame(width: w * 1.3, height: h * 0.62).position(x: w / 2, y: h * 1.04)
                ForEach(compact ? clear(things) : things) { thing in
                    Image(systemName: thing.icon).resizable().scaledToFit().foregroundStyle(thing.color)
                        .frame(width: thing.size * h * 1.2, height: thing.size * h).position(x: thing.x * w, y: thing.y * h)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
