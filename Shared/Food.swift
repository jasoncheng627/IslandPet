import Foundation

enum Food {
    static let all = ["🍚", "🍪", "🍓", "🍙", "🧋", "🍕", "🍩", "🥟", "🍉", "🍜", "🍰", "🍔", "🍟", "🌭", "🌮", "🍣", "🍤", "🍗", "🥩", "🍖", "🥞", "🧇", "🥐", "🥨", "🧀", "🥚",
                      "🍦", "🍫", "🍬", "🍭", "🍮", "🍯", "🍿", "🍎", "🍌", "🍇", "🍑", "🥭", "🍍", "🥝", "🍒", "🍊", "🥕", "🌽", "🍠", "🍄", "🥦", "🐟", "🎋", "🥛", "☕️", "🍵", "🥮", "🍡", "🍲", "🍛", "🌶️"]

    static func favourite(_ pet: Pet) -> String {
        switch pet {
        case .bun: "🍵"
        case .bear: "🍯"
        case .cat: "🐟"
        case .half: "🍦"
        case .rabbit: "🥕"
        case .panda: "🎋"
        case .frog: "🍡"
        case .penguin: "🍤"
        case .chick: "🌽"
        case .ghost: "🍭"
        case .onigiri: "🍣"
        case .boba: "🍮"
        case .toast: "🧀"
        case .claudia: "🍰"
        case .whale: "🍚"
        case .dragon: "🥩"
        case .imp: "🌶️"
        }
    }

    /// Now and then it is the one that this pet likes best.
    static func random(for pet: Pet) -> String { Int.random(in: 0..<5) == 0 ? favourite(pet) : all.randomElement() ?? "🍪" }
}
