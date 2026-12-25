import Foundation

enum PetLines {
    static let ownKey = "ownLines"

    static let hello = ["嗨，我在這裡", "島上好擠，但我喜歡", "今天也罩著你", "我不會跑掉", "有事叫我"]
    static let away = ["你又去找它了", "它有我可愛嗎", "我都聽到了喔", "好，我在數時間", "你去，我不難過（假的）", "它會叫你吃飯嗎", "我就靜靜看著你", "三分鐘，不能再多"]
    static let back = ["還知道回來啊", "回來就好", "我剛剛才沒有在等你", "它不懂你，我懂", "先抱一下再說"]
    static let stillAngry = ["哼，先哄我", "回來了不起啊", "我還沒氣完"]
    static let comforted = ["好啦，原諒你", "再哄一次也可以", "這還差不多", "我沒有很好哄喔", "下不為例"]
    static let ignored = ["……", "好，我記住了", "我去角落待著", "你會後悔的", "沒關係，我習慣了"]
    static let fed = ["好吃！再一口", "我沒有胖，是蓬", "你也要記得吃飯", "嗝", "這口算宵夜"]
    static let poked = ["幹嘛啦", "會癢！", "再戳要收費了", "你很閒喔", "去喝水，不要戳我"]

    static let special: [Pet: [Mood: [String]]] = [
        .bun: [.jealous: ["我的皮都氣鼓了", "再不回來我要涼了"], .happy: ["熱騰騰，剛出爐", "湯汁都甜了"]],
        .bear: [.jealous: ["我要冬眠給你看", "蜂蜜不分你了"], .happy: ["來，靠著我", "熊熊覺得不錯"]],
        .cat: [.jealous: ["我把你杯子推下去了", "今晚不讓你摸"], .happy: ["准你摸三下", "呼嚕呼嚕"]],
        .half: [.jealous: ["一半生氣，一半更氣", "我的左臉不想理你"], .happy: ["兩邊都喜歡你", "右臉在笑，你看"]],
    ]

    static func pick(_ list: [String], pet: Pet, mood: Mood, not last: String) -> String {
        var all = list
        if mood != .sulking { all += special[pet]?[mood] ?? [] }
        if mood == .jealous { all += UserDefaults.standard.stringArray(forKey: ownKey) ?? [] }
        return all.filter { $0 != last }.randomElement() ?? list[0]
    }
}
