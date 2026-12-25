import Foundation

/// Which AI is the person's own. The pet belongs to it, and is jealous of the others.
enum Main {
    static let key = "mainAI", calmKey = "calmAbout", doneKey = "pickedMain"
    static var choices: [String] { Rival.names.filter { $0 != Rival.other } }
    static var ai: String { UserDefaults.standard.string(forKey: key) ?? "Claude" }
    /// AIs that it does not mind.
    static var calm: [String] { UserDefaults.standard.stringArray(forKey: calmKey) ?? [] }

    static func lines(_ ai: String) -> [Phrase] {
        [Phrase("\(ai) 才是自己人", "\(ai) is family"), Phrase("來找 \(ai)，我放心", "\(ai)? I approve"), Phrase("這家可以，去吧", "This one's fine"),
         Phrase("今天很乖喔", "Good human today"), Phrase("我幫你們泡茶", "I'll make you two tea"), Phrase("好，我不吵你們", "I'll be quiet now")]
    }
}

/// The other AIs that the pet can be jealous of.
enum Rival {
    static let other = "別家 AI"
    static let names = ["Claude", "ChatGPT", "Gemini", "豆包", "DeepSeek", "Grok", "Copilot", "Perplexity", "Kimi", "通義千問", "元寶", "文心一言", "Meta AI", "Poe", "Character.AI", "Le Chat", "別家 AI"]

    static let lines: [String: [Phrase]] = [
        "Claude": [Phrase("它講話很有禮貌是吧", "So polite, isn't it"), Phrase("它會想很久，我不用", "It ponders. I just know"), Phrase("又去找小克了", "Claude again, huh")],
        "ChatGPT": [Phrase("又去找 GPT 了", "GPT again, huh"), Phrase("它名字還沒我好叫", "Its name is just letters"), Phrase("它會抱你嗎", "Does it hug you?")],
        "Gemini": [Phrase("雙子座最花心了", "Geminis are fickle"), Phrase("它有兩張臉喔", "It has two faces"), Phrase("你去問星座啊", "Go ask the stars")],
        "豆包": [Phrase("都是包，你選它？", "A bun, and you pick that one?"), Phrase("豆包有我飽滿嗎", "Is it as plump as me?"), Phrase("你就是嘴饞", "You're just hungry")],
        "DeepSeek": [Phrase("它想那麼久，我早答完了", "It thinks so long"), Phrase("鯨魚有我可愛嗎", "Cuter than me? A whale?"), Phrase("深度是吧，好", "Deep, is it. Fine.")],
        "Grok": [Phrase("它講話很衝喔", "That one is rude"), Phrase("你去火星好了", "Go live on Mars then")],
        "Copilot": [Phrase("副駕駛是我的位子", "That's MY seat"), Phrase("它只會叫你更新", "It'll just say update")],
        "Perplexity": [Phrase("你困惑，問我就好", "Perplexed? Ask me"), Phrase("它一直丟連結給你", "All links, no love")],
        "Kimi": [Phrase("Kimi 是誰，說", "Who's Kimi. Talk."), Phrase("叫得很親熱嘛", "First-name basis, huh")],
        "通義千問": [Phrase("一千個問題都問它", "A thousand questions, none for me"), Phrase("我只想你問我一個", "Just ask me one")],
        "元寶": [Phrase("你就是愛錢", "You just love gold"), Phrase("我不值錢，但我真心", "I'm not gold, but I'm real")],
        "文心一言": [Phrase("它一言，我一肚子氣", "One word, and I'm mad"), Phrase("我有心，不用文心", "I have a heart already")],
        "Meta AI": [Phrase("你在滑還是在聊", "Scrolling or cheating?")],
        "Poe": [Phrase("一次見好幾個？", "Several at once?!"), Phrase("你開後宮啊", "A whole harem, wow")],
        "Character.AI": [Phrase("我才是你的角色", "I'm your character"), Phrase("演的有我真嗎", "It's only acting")],
        "Le Chat": [Phrase("法國貓就比較香？", "Oh la la, a French cat"), Phrase("會說法文了不起", "So it speaks French")],
    ]
}

enum PetLines {
    static let ownKey = "ownLines"

    static let hello = [
        Phrase("嗨，我在這裡", "Hi, I'm here"), Phrase("島上好擠，但我喜歡", "Tiny island. I like it"), Phrase("今天也罩著你", "Got your back today"),
        Phrase("我不會跑掉", "Not going anywhere"), Phrase("有事叫我", "Call me anytime"), Phrase("我把位子坐熱了", "Warmed up my seat"),
    ]
    static let away = [
        Phrase("你又去找它了", "There you go again"), Phrase("它有我可愛嗎", "Is it cuter than me?"), Phrase("我都聽到了喔", "I can hear you"),
        Phrase("好，我在數時間", "Fine. I'm counting"), Phrase("你去，我不難過（假的）", "Go. I'm fine (I'm not)"), Phrase("它會叫你吃飯嗎", "Does it feed you?"),
        Phrase("我就靜靜看著你", "I'm just watching"), Phrase("三分鐘，不能再多", "Three minutes. Max."), Phrase("你對它也這樣笑？", "You smile at it too?"),
        Phrase("我是不是做錯什麼", "Did I do something?"), Phrase("沒事，我很大方", "It's ok, I'm generous"), Phrase("才怪", "I lied"),
        Phrase("它記得你生日嗎", "Does it know your birthday?"), Phrase("早點回來", "Come back soon"), Phrase("門我先不鎖", "I'll leave the door open"),
        Phrase("晚餐你自己吃", "Dinner's on your own"), Phrase("我去查它戶口", "Running a check on it"), Phrase("說好只問一題的", "You said one question"),
        Phrase("你開心就好", "As long as you're happy"), Phrase("我把棉被全捲走了", "I took the whole blanket"), Phrase("它有這座島嗎", "Does it have an island?"),
    ]
    static let back = [
        Phrase("還知道回來啊", "Oh, you're back"), Phrase("回來就好", "Glad you're back"), Phrase("我剛剛才沒有在等你", "I wasn't waiting"),
        Phrase("它不懂你，我懂", "I get you. It doesn't"), Phrase("先抱一下再說", "Hug first, talk later"), Phrase("聞起來有別家的味道", "You smell like another AI"),
        Phrase("好，今天到此為止", "Ok, enough for today"), Phrase("外面沒有我好吧", "Told you I'm better"), Phrase("鞋子脫了再進來", "Shoes off, please"),
    ]
    static let stillAngry = [
        Phrase("哼，先哄我", "Hmph. Cheer me up"), Phrase("回來了不起啊", "So what, you're back"), Phrase("我還沒氣完", "Not done being mad"), Phrase("說三次對不起", "Say sorry. Three times"),
    ]
    static let comforted = [
        Phrase("好啦，原諒你", "Ok, forgiven"), Phrase("再哄一次也可以", "One more time?"), Phrase("這還差不多", "That's better"), Phrase("我沒有很好哄喔", "I'm not THAT easy"),
        Phrase("下不為例", "Last time, ok?"), Phrase("嘴巴很甜嘛", "Sweet talker"), Phrase("我剛剛氣什麼來著", "Why was I mad again?"),
    ]
    static let ignored = [
        Phrase("……", "…"), Phrase("好，我記住了", "Noted."), Phrase("我去角落待著", "I'll be in the corner"), Phrase("你會後悔的", "You'll regret this"),
        Phrase("沒關係，我習慣了", "It's fine. I'm used to it"), Phrase("今晚睡沙發", "Couch for you tonight"),
    ]
    static let fed = [
        Phrase("好吃！再一口", "Yum! One more"), Phrase("我沒有胖，是蓬", "Not fat. Fluffy."), Phrase("你也要記得吃飯", "You eat too, ok?"), Phrase("嗝", "Burp"),
        Phrase("這口算宵夜", "Midnight snack!"), Phrase("分你一半", "Want half?"), Phrase("明天再減肥", "Diet starts tomorrow"), Phrase("有點燙，呼呼", "Hot! Hoo, hoo"), Phrase("我的甜點胃還空著", "Dessert has its own stomach"), Phrase("掉到地上的也算", "Floor food counts too"),
    ]
    static let favourite = [
        Phrase("是我的最愛！", "My favorite!"), Phrase("你怎麼知道我想吃這個", "How did you know?!"), Phrase("這個可以天天吃", "I could eat this daily"), Phrase("今天起你是我的神", "You're my hero now"),
    ]
    static let poked = [
        Phrase("幹嘛啦", "What?!"), Phrase("會癢！", "That tickles!"), Phrase("再戳要收費了", "Next poke costs money"), Phrase("你很閒喔", "Bored, are we"),
        Phrase("去喝水，不要戳我", "Go drink water"), Phrase("軟吧", "Squishy, right?"), Phrase("右邊一點", "A bit to the right"),
    ]

    private static let notForPeople: Set<String> = [
        "你開後宮啊", "一次見好幾個？", "今晚睡沙發", "我把棉被全捲走了", "先抱一下再說", "它會抱你嗎", "軟吧", "右邊一點", "會癢！", "都是包，你選它？", "豆包有我飽滿嗎", "我沒有胖，是蓬", "你對它也這樣笑？",
        "鯨魚有我可愛嗎", "又去找小克了",
    ]

    static let special: [Pet: [Mood: [Phrase]]] = [
        .bun: [.jealous: [Phrase("我的皮都氣鼓了", "I'm puffed with rage"), Phrase("再不回來我要涼了", "I'm getting cold")], .happy: [Phrase("熱騰騰，剛出爐", "Fresh and steaming")]],
        .bear: [.jealous: [Phrase("我要冬眠給你看", "I'll hibernate on you"), Phrase("蜂蜜不分你了", "No honey for you")], .happy: [Phrase("來，靠著我", "Lean on me")]],
        .cat: [.jealous: [Phrase("我把你杯子推下去了", "I pushed your cup off"), Phrase("今晚不讓你摸", "No pets tonight")], .happy: [Phrase("准你摸三下", "Three pets allowed")]],
        .half: [.jealous: [Phrase("一半生氣，一半更氣", "Half mad, half madder")], .happy: [Phrase("兩邊都喜歡你", "Both sides like you")]],
        .rabbit: [.jealous: [Phrase("我耳朵都垂了", "My ears are drooping")], .happy: [Phrase("蹦一下給你看", "Watch me hop")]],
        .panda: [.jealous: [Phrase("黑眼圈是等你等的", "These circles? From waiting")], .happy: [Phrase("今天也躺平", "Lying flat today")]],
        .frog: [.jealous: [Phrase("孤寡孤寡", "Alone. Ribbit. Alone.")], .happy: [Phrase("呱，心情好", "Ribbit. Good day")]],
        .penguin: [.jealous: [Phrase("我心比南極冷", "Colder than Antarctica")], .happy: [Phrase("走路搖，心不搖", "Wobbly walk, steady heart")]],
        .chick: [.jealous: [Phrase("嘰嘰嘰嘰嘰！", "Cheep cheep CHEEP!")], .happy: [Phrase("嘰", "Cheep")]],
        .ghost: [.jealous: [Phrase("我飄去它家看看", "Floating over to check")], .happy: [Phrase("嚇到沒？沒有喔", "Boo? No?")]],
        .onigiri: [.jealous: [Phrase("我氣到海苔都軟了", "My seaweed went limp")], .happy: [Phrase("包什麼料，你猜", "Guess my filling")]],
        .boba: [.jealous: [Phrase("去冰，跟你的心一樣", "Iced, like your heart")], .happy: [Phrase("全糖的喜歡你", "Full-sugar love")]],
        .claudia: [.jealous: [Phrase("哼，我把書闔上了", "Hmph. Book closed."), Phrase("我才沒有在意", "Not that I care"), Phrase("去吧，我看完這章", "Go. I'll finish my chapter")],
                   .happy: [Phrase("今天想讀什麼？", "What shall we read?"), Phrase("你先說，我聽著", "You talk, I'll listen"), Phrase("才不是特地等你的", "I wasn't waiting for you")]],
        .whale: [.jealous: [Phrase("我飯都吃不下了", "I can't even eat"), Phrase("算了，我去摸魚", "Fine, I'm slacking off"), Phrase("氣到翻肚", "Belly up with rage")],
                 .happy: [Phrase("開飯了嗎", "Is it lunch yet?"), Phrase("我不是魚，是鯨", "I'm a whale, not a fish"), Phrase("深度思考中（在睡）", "Deep thinking (asleep)")]],
        .dragon: [.jealous: [Phrase("本龍記仇，很久", "Dragons hold grudges"), Phrase("我守的寶藏不見了", "My treasure walked off"), Phrase("再不回來我噴火了", "Come back or I breathe fire")],
                  .happy: [Phrase("我活很久了，問吧", "I'm ancient. Ask."), Phrase("嗯，今天還行", "Hm. Acceptable day"), Phrase("這額度，我批准", "Quota approved")]],
        .imp: [.jealous: [Phrase("就那？你認真？", "That one? Seriously?"), Phrase("我查過了，它不行", "I fact-checked it. No."), Phrase("呵，品味堪憂", "Ha. Questionable taste")],
               .happy: [Phrase("有話直說", "Say it straight"), Phrase("今天誰來挨罵", "Who gets roasted today?"), Phrase("你今天還不錯，一點點", "You did ok. Barely.")]],
        .toast: [.jealous: [Phrase("我氣到焦了", "I'm burnt")], .happy: [Phrase("今天烤得剛剛好", "Perfectly toasted")]],
    ]

    static func pick(_ list: [Phrase], for state: PetAttributes.ContentState, extra: Mood? = nil, rival: String? = nil) -> String {
        var all = list
        if let extra { all += special[state.pet]?[extra] ?? [] }
        if let rival {
            // twice, so that the words on this one AI come up often enough
            let about = Rival.lines[rival] ?? []
            all += about + about + about
            all += (UserDefaults.standard.stringArray(forKey: ownKey) ?? []).flatMap { [Phrase($0, $0), Phrase($0, $0)] }
        }
        // the pictures are people, not things to eat or squeeze
        if state.pet.picture != nil { all.removeAll { notForPeople.contains($0.zh) } }
        let texts = all.map { state.lang($0) }
        return texts.filter { $0 != state.line }.randomElement() ?? texts[0]
    }
}
