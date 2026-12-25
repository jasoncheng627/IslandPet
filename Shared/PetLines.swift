import Foundation

enum PetLines {
    static let hello = ["我上島了", "島上好擠，但我喜歡", "熱騰騰，剛出爐", "今天也罩著你", "我就在這裡，不會跑"]
    static let away = ["你又去找它了", "它有我好吃嗎", "我都聽到了喔", "好，我在數時間", "你去，我不難過（假的）", "我的皮都氣鼓了"]
    static let back = ["還知道回來啊", "回來就好", "我剛剛才沒有在等你", "它不懂你，我懂", "先別說話，抱一下"]
    static let comforted = ["好啦，原諒你", "再哄一次也可以", "這還差不多", "湯汁都甜了", "我沒有很好哄喔"]
    static let ignored = ["……", "我把自己蒸了算了", "好，我記住了", "我去角落冒煙", "你會後悔的，咬到會燙"]

    static func pick(_ list: [String], not last: String = "") -> String {
        list.filter { $0 != last }.randomElement() ?? list[0]
    }
}
