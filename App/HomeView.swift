import ActivityKit
import SwiftUI
import UserNotifications

struct HomeView: View {
    @AppStorage(PetIsland.nagKey) private var nag = false
    @AppStorage(Weather.fahrenheitKey) private var fahrenheit = false
    @AppStorage(Main.key) private var mainAI = "Claude"
    @AppStorage(Main.doneKey) private var picked = false
    @State private var picking = false
    @AppStorage(Voice.key) private var sounds = true
    @AppStorage(Voice.speakKey) private var speaks = false
    @State private var state = PetIsland.saved
    @State private var today = Today.now
    @State private var onIsland = false
    @State private var problem = ""
    @State private var ownLines: [String] = []
    @State private var draft = ""
    @Environment(\.scenePhase) private var phase

    private let clay = Color(red: 0.77, green: 0.42, blue: 0.30)
    private var l: Lang { state.lang }

    var body: some View {
        NavigationStack {
            List {
                pet
                if !problem.isEmpty { Section { Text(verbatim: problem).foregroundStyle(.red) } }
                snacks
                looks
                day
                Section { NavigationLink(l("打開 AI 就自動反應：設定教學", "Make it react by itself: how to")) { SetupView(l: l) } }
                settings
                lines
                Section { NavigationLink(l("角色圖的作者與授權", "Art credits")) { CreditsView(l: l) } }
            }
            .navigationTitle(state.pet.name(l))
        }
        .sheet(isPresented: $picking, onDismiss: { picked = true; reload() }) { MainPicker(l: l, pet: state.pet) }
        .task { reload(); if !picked { picking = true } }
        .onReceive(NotificationCenter.default.publisher(for: .petChanged)) { _ in withAnimation { state = PetIsland.saved } }
        .onChange(of: phase, initial: true) { Voice.inFront = phase == .active; if phase == .active { reload() } }
        .onChange(of: fahrenheit) { run { await PetIsland.refreshWeather() } }
        .onChange(of: nag) { if nag { askForNotifications() } }
    }

    private var pet: some View {
        Section {
            VStack(spacing: 10) {
                ZStack {
                    BackdropView(place: state.backdrop.place(sky: state.sky, night: state.night))
                    PetStage(state: state, size: 130).offset(y: 12)
                }
                .frame(height: 190).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                Text(verbatim: state.line).font(.headline)
                if let since = state.awaySince {
                    HStack(spacing: 4) {
                        Text(verbatim: l("正在氣你去 \(state.rival)", "Mad about \(state.rival)"))
                        Text(timerInterval: since...since.addingTimeInterval(PetAttributes.longestVisit), countsDown: false).monospacedDigit()
                    }
                    .font(.subheadline).foregroundStyle(.secondary)
                }
                HStack {
                    if state.mood == .happy {
                        Button(l("餵一口", "Feed")) { run { try await PetIsland.feed() } }.buttonStyle(.borderedProminent)
                        Button(l("戳一下", "Poke")) { run { try await PetIsland.poke() } }.buttonStyle(.bordered)
                    } else {
                        Button(l("哄哄他", "Cheer up")) { run { try await PetIsland.comfort() } }.buttonStyle(.borderedProminent)
                        Button(l("不管他", "Ignore")) { run { try await PetIsland.ignore() } }.buttonStyle(.bordered)
                    }
                }
                .tint(clay)
            }
            .frame(maxWidth: .infinity)
            Toggle(l("顯示在靈動島", "Show on the Dynamic Island"), isOn: Binding(get: { onIsland }, set: { on in run { if on { try await PetIsland.show() } else { await PetIsland.hide() } } }))
        } footer: {
            Text(verbatim: l("這個開關只管看不看得到，跟生不生氣沒關係。系統一次最多讓它待 8 小時，想要整天都在，看設定教學。", "This only shows or hides it. iOS lets it stay for 8 hours at a time; the how-to keeps it there all day."))
        }
    }

    private var snacks: some View {
        Section {
            strip {
                ForEach([Food.favourite(state.pet)] + Food.all.filter { $0 != Food.favourite(state.pet) }, id: \.self) { snack in
                    Button { run { try await PetIsland.feed(snack) } } label: { Text(verbatim: snack).font(.system(size: 30)).frame(width: 46, height: 46) }
                        .buttonStyle(.plain)
                }
            }
        } header: {
            Text(verbatim: l("點一個餵牠", "Tap to feed"))
        } footer: {
            Text(verbatim: l("第一個是\(state.pet.name(.hant))的最愛，餵一次得兩顆心。", "The first is its favorite: two hearts."))
        }
    }

    private var looks: some View {
        Section(l("打扮", "Looks")) {
            strip {
                ForEach(Pet.allCases.filter { $0.picture != nil } + Pet.allCases.filter { $0.picture == nil }) { item in
                    choice(item.name(l), on: state.pet == item) { PetView(pet: item, mood: .happy).frame(width: 54, height: 54) } action: { edit { $0.pet = item }; Voice.play(.happy, item) }
                }
            }
            if state.pet.picture == nil {
                strip {
                    ForEach(Hat.allCases) { item in
                        choice(item.name(l), on: state.hat == item) { PetView(pet: state.pet, mood: .happy, hat: item).frame(width: 50, height: 54) } action: { edit { $0.hat = item } }
                    }
                }
            }
            strip {
                ForEach(Backdrop.allCases) { item in
                    choice(item.name(l), on: state.backdrop == item) {
                        BackdropView(place: item.place(sky: state.sky, night: state.night)).frame(width: 92, height: 50).clipShape(RoundedRectangle(cornerRadius: 9))
                    } action: { edit { $0.backdrop = item } }
                }
            }
        }
    }

    private func strip<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 10) { content() }.padding(2) }
    }

    private func choice<Picture: View>(_ name: String, on: Bool, @ViewBuilder picture: () -> Picture, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                picture()
                Text(verbatim: name).font(.caption).foregroundStyle(.primary)
            }
            .padding(7)
            .background(on ? clay.opacity(0.18) : Color(.secondarySystemFill).opacity(0.5), in: RoundedRectangle(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(on ? clay : .clear, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var day: some View {
        Section(l("今天", "Today")) {
            LabeledContent(l("找 \(mainAI)", "With \(mainAI)"), value: l("\(today.loyal ?? 0) 次", "\(today.loyal ?? 0)"))
            LabeledContent(l("去別家", "Visits to others"), value: l("\(today.visits) 次", "\(today.visits)"))
            LabeledContent(l("總共待了", "Time there"), value: l("\(Int(today.seconds / 60)) 分鐘", "\(Int(today.seconds / 60)) min"))
            if let most = today.byRival.max(by: { $0.value < $1.value }) {
                LabeledContent(l("最常去", "Mostly"), value: most.key)
            }
            LabeledContent(l("你們的關係", "Your bond"), value: "\(Bond.name(state.hearts, l)) ♥ \(state.hearts)")
            if let next = Bond.next(state.hearts) {
                ProgressView(value: Double(state.hearts), total: Double(next)) { Text(verbatim: l("再 \(next - state.hearts) 顆心就升級", "\(next - state.hearts) hearts to the next level")).font(.footnote) }.tint(clay)
            }
        }
    }

    private var settings: some View {
        Section {
            Button { picking = true } label: {
                LabeledContent(l("主 AI 和吃醋對象", "Main AI and rivals"), value: mainAI).foregroundStyle(.primary)
            }
            NavigationLink { CityView(l: l) { place in Place.chosen = place; run { await PetIsland.refreshWeather() } } } label: {
                LabeledContent(l("天氣的城市", "Weather city"), value: state.city.isEmpty ? Place.chosen.name : "\(state.city) \(state.temperature)")
            }
            Toggle(l("用華氏 °F", "Use °F"), isOn: $fahrenheit)
            Picker(l("語言", "Language"), selection: Binding(get: { state.lang }, set: { setLanguage($0) })) {
                ForEach(Lang.allCases) { Text(verbatim: $0.name).tag($0) }
            }
            Toggle(l("音效", "Sounds"), isOn: $sounds)
            Toggle(l("在 App 裡把台詞唸出來", "Read its lines aloud in the app"), isOn: $speaks)
            Toggle(l("待太久就通知催我", "Nag me when I stay too long"), isOn: $nag)
        } header: {
            Text(verbatim: l("設定", "Settings"))
        } footer: {
            Text(verbatim: l("靜音時不會出聲。在別家待到 5、15、30 分鐘時各通知一次。", "No sounds in silent mode. After 5, 15 and 30 minutes with another AI."))
        }
    }

    private var lines: some View {
        Section {
            ForEach(ownLines, id: \.self) { Text(verbatim: $0) }
                .onDelete { ownLines.remove(atOffsets: $0); saveLines() }
            HStack {
                TextField(l("例如：你晚餐自己吃", "Like: cook your own dinner"), text: $draft)
                Button(l("加入", "Add")) {
                    let line = String(draft.trimmingCharacters(in: .whitespacesAndNewlines).prefix(l == .en ? 28 : 16))
                    if !line.isEmpty, !ownLines.contains(line) { ownLines.append(line); saveLines() }
                    draft = ""
                }
            }
        } header: {
            Text(verbatim: l("自己寫吃醋的話", "Your own jealous lines"))
        } footer: {
            Text(verbatim: l("最多 16 個字。只存在這支手機。", "Up to 28 letters. Kept on this iPhone only."))
        }
    }

    private func saveLines() { UserDefaults.standard.set(ownLines, forKey: PetLines.ownKey) }

    private func edit(_ change: @escaping (inout PetAttributes.ContentState) -> Void) {
        run { try await PetIsland.change(start: false, change) }
    }

    private func setLanguage(_ new: Lang) {
        UserDefaults.standard.set(new.rawValue, forKey: Lang.key)
        run {
            try await PetIsland.change(start: false) { $0.line = PetLines.pick($0.mood == .happy ? PetLines.hello : PetLines.stillAngry, for: $0) }
            await PetIsland.refreshWeather()
        }
    }

    private func reload() {
        state = PetIsland.saved
        today = Today.now
        ownLines = UserDefaults.standard.stringArray(forKey: PetLines.ownKey) ?? []
        onIsland = PetIsland.current != nil
    }

    private func askForNotifications() {
        Task { @MainActor in
            let ok = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
            if !ok { nag = false; problem = l("請到 設定 › 通知，允許這個 App 傳通知。", "Allow notifications for this app in Settings.") }
        }
    }

    private func run(_ work: @escaping @MainActor () async throws -> Void) {
        Task { @MainActor in
            problem = ActivityAuthorizationInfo().areActivitiesEnabled ? "" : l("請到 設定 › App › 小籠包上島，打開「即時動態」。", "Turn on Live Activities for this app in Settings.")
            do { try await work() } catch { problem = l("沒成功：", "It failed: ") + error.localizedDescription }
            reload()
        }
    }
}

/// The first question: whose pet is it, and whom does it mind?
struct MainPicker: View {
    var l: Lang
    var pet: Pet
    @AppStorage(Main.key) private var mainAI = "Claude"
    @State private var calm = Set(Main.calm)
    @Environment(\.dismiss) private var dismiss
    private let clay = Color(red: 0.77, green: 0.42, blue: 0.30)

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 24) {
                        PetView(pet: pet, mood: .happy).frame(width: 84, height: 84)
                        PetView(pet: pet, mood: .jealous).frame(width: 84, height: 84)
                    }
                    .frame(maxWidth: .infinity)
                }
                .listRowBackground(Color.clear)
                Section {
                    Picker(l("主 AI", "Main AI"), selection: $mainAI) { ForEach(Main.choices, id: \.self) { Text(verbatim: $0).tag($0) } }
                } footer: {
                    Text(verbatim: l("打開它，寵物就開心。", "Opening this one makes the pet happy."))
                }
                Section {
                    ForEach(Rival.names.filter { $0 != mainAI }, id: \.self) { name in
                        Toggle(isOn: Binding(get: { !calm.contains(name) }, set: { on in
                            if on { calm.remove(name) } else { calm.insert(name) }
                            UserDefaults.standard.set(calm.sorted(), forKey: Main.calmKey)
                        })) { Text(verbatim: name) }
                    }
                } header: {
                    Text(verbatim: l("對誰吃醋", "Jealous of"))
                } footer: {
                    Text(verbatim: l("關掉的，打開也沒關係。", "It doesn't mind the ones you turn off."))
                }
            }
            .tint(clay)
            .navigationTitle(l("你的 AI 是誰？", "Who is your AI?"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(l("好了", "Done")) { dismiss() } } }
        }
    }
}

/// Finds any city in the world.
struct CityView: View {
    var l: Lang
    var choose: (Place) -> Void
    @State private var text = ""
    @State private var found: [Place] = []
    @State private var note = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            if text.isEmpty {
                Section(l("常用", "Common")) { rows(Place.quick) }
            } else {
                if !note.isEmpty { Text(verbatim: note).foregroundStyle(.secondary) }
                rows(found)
            }
        }
        .searchable(text: $text, placement: .navigationBarDrawer(displayMode: .always), prompt: Text(verbatim: l("打城市名，中文或英文", "Type a city")))
        .task(id: text) {
            let query = text.trimmingCharacters(in: .whitespaces)
            guard !query.isEmpty else { found = []; note = ""; return }
            try? await Task.sleep(for: .seconds(0.4))
            guard !Task.isCancelled else { return }
            let result = await Weather.search(query, l)
            guard !Task.isCancelled else { return }
            found = result ?? []
            note = result == nil ? l("連不上網路，等一下再試。", "No connection. Try again.") : found.isEmpty ? l("找不到，換英文名試試。", "Nothing found.") : ""
        }
        .navigationTitle(l("天氣的城市", "Weather city"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func rows(_ places: [Place]) -> some View {
        ForEach(places) { place in
            Button { choose(place); dismiss() } label: {
                VStack(alignment: .leading) {
                    Text(verbatim: Place.quick.contains(place) ? l(place.name, PetIsland.englishName(place)) : place.name).foregroundStyle(.primary)
                    if !Place.quick.contains(place), !place.detail.isEmpty { Text(verbatim: place.detail).font(.footnote).foregroundStyle(.secondary) }
                }
            }
        }
    }
}

struct CreditsView: View {
    var l: Lang

    var body: some View {
        List {
            Section(l("Claude 御姐、大肥魚、GPT 白龍、Grok 小惡魔", "Claude Lady, Big Fat Fish, GPT Dragon, Grok Imp")) {
                Text(verbatim: l("立繪：CrossPet", "Pictures: CrossPet"))
                Text(verbatim: l("大肥魚：原型「溟月」上善無形，鯨魚娘 ZipZipPipe", "Big Fat Fish: 上善无形 (original), ZipZipPipe (whale maid)"))
                Text(verbatim: l("GPT 白龍、Grok 小惡魔的設定：B 站 ZipZipPipe", "GPT Dragon, Grok Imp designs: ZipZipPipe"))
                Text(verbatim: l("Claude 御姐：社群設定", "Claude Lady: a community design"))
                if let url = URL(string: "https://github.com/lokicorvus/crosspet") { Link("github.com/lokicorvus/crosspet", destination: url) }
            }
            Section {
                if let url = URL(string: "https://creativecommons.org/licenses/by-nc-sa/4.0/") { Link("CC BY-NC-SA 4.0", destination: url) }
            } footer: {
                Text(verbatim: l("圖有裁切和縮小。不能商用，改過的要用同樣授權分享。非官方同人作品，和各家公司無關。其他角色和程式：MIT。", "The pictures were cropped and scaled. No commercial use; share changes under the same licence. An unofficial fan work, not linked to these companies. All other pets and the code: MIT."))
            }
        }
        .navigationTitle(l("作者與授權", "Credits"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SetupView: View {
    var l: Lang
    @Environment(\.openURL) private var openURL

    var body: some View {
        List {
            steps(l("第一個：打開就有反應", "1. React when you open it"), [
                l("捷徑 › 自動化 › ＋ › App", "Shortcuts › Automation › + › App"),
                l("選一個 AI，「已打開」，「立即執行」", "Pick one AI, Is Opened, Run Immediately"),
                l("搜尋「我打開 AI 了」，加進去，選是哪一家", "Add “I opened an AI” and choose which one"),
                l("每個 AI 各做一條，主 AI 也做。以後換主 AI 不用重設", "One for each AI, your main one too. Changing the main AI later needs no new setup"),
                l("想要震動，再加一個「震動裝置」", "For a buzz, add “Vibrate Device”"),
            ])
            steps(l("第二個：離開就停止計時", "2. Stop when you leave"), [
                l("再按 ＋ › App，把那些 AI 全選在一起", "+ › App again, all of those apps at once"),
                l("改成「已關閉」，「立即執行」", "Is Closed, Run Immediately"),
                l("搜尋「我回來了」，加進去", "Add “I'm back”"),
            ])
            steps(l("第三個：讓它整天都在", "3. Keep it there all day"), [
                l("＋ › 特定時間 › 每天，「立即執行」", "+ › Time of Day › Daily, Run Immediately"),
                l("搜尋「把寵物放到靈動島」，加進去", "Add “Put the pet on the Dynamic Island”"),
                l("做三個：06:00、13:30、21:00", "Three of them: 06:00, 13:30, 21:00"),
            ])
            steps(l("靈動島怎麼用", "Using the island"), [
                l("點一下：打開 App", "Tap: opens the app"),
                l("長按：展開，才看得到按鈕", "Touch and hold: opens the stage with its buttons"),
                l("過一下會自己收起來，這是系統規定的。鎖定畫面上會一直是大的", "It closes by itself; iOS decides that. On the Lock Screen it stays large"),
            ])
            Section {
                Button(l("打開捷徑", "Open Shortcuts")) { if let url = URL(string: "shortcuts://") { openURL(url) } }
            } footer: {
                Text(verbatim: l("想要每一家講不同的話，就每一家各做一個。懶得分，就全部選在同一個，家名選「別家 AI」。", "One automation for each AI gives each its own lines. Or put them all in one and choose “別家 AI”."))
            }
        }
        .navigationTitle(l("設定教學", "How to"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func steps(_ title: String, _ items: [String]) -> some View {
        Section(title) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in Text(verbatim: "\(index + 1). \(item)") }
        }
    }
}
