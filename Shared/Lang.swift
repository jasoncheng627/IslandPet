import Foundation

/// The app's own switch for its words. Simplified Chinese is made from the traditional text.
enum Lang: String, Codable, Hashable, CaseIterable, Identifiable {
    case hant, hans, en
    static let key = "lang"
    var id: String { rawValue }
    var name: String { self == .hant ? "繁體中文" : self == .hans ? "简体中文" : "English" }

    static var system: Lang {
        let id = Locale.preferredLanguages.first ?? "zh-Hant"
        guard id.hasPrefix("zh") else { return .en }
        return id.contains("Hans") || id.hasSuffix("CN") || id.hasSuffix("SG") ? .hans : .hant
    }

    static var chosen: Lang { Lang(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? system }

    func callAsFunction(_ zh: String, _ en: String) -> String {
        switch self {
        case .hant: return zh
        case .hans: return zh.applyingTransform(StringTransform(rawValue: "Hant-Hans"), reverse: false) ?? zh
        case .en: return en
        }
    }

    func callAsFunction(_ phrase: Phrase) -> String { self(phrase.zh, phrase.en) }
}

struct Phrase {
    var zh: String
    var en: String
    init(_ zh: String, _ en: String) { self.zh = zh; self.en = en }
}
