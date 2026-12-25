import ActivityKit
import SwiftUI
import UserNotifications

struct HomeView: View {
    @AppStorage(PetIsland.cityKey) private var city = City.taipei.rawValue
    @AppStorage(PetIsland.nagKey) private var nag = false
    @State private var state = PetAttributes.ContentState()
    @State private var today = Today()
    @State private var onIsland = false
    @State private var problem = ""
    @State private var ownLines: [String] = []
    @State private var draft = ""
    @Environment(\.scenePhase) private var phase

    var body: some View {
        NavigationStack {
            List {
                pet
                if !problem.isEmpty { Section { Text(problem).foregroundStyle(.red) } }
                day
                Section { NavigationLink("打開 ChatGPT 就自動吃醋：設定教學") { SetupView() } }
                choices
                lines
            }
            .navigationTitle(state.pet.rawValue)
        }
        .task { reload() }
        .onChange(of: phase) { if phase == .active { reload() } }
        .onChange(of: city) { run { await PetIsland.refreshWeather() } }
        .onChange(of: nag) { if nag { askForNotifications() } }
    }

    private var pet: some View {
        Section {
            VStack(spacing: 8) {
                PetView(pet: state.pet, mood: state.mood).frame(height: 160)
                Text(state.line).font(.headline)
                if let since = state.awaySince {
                    HStack(spacing: 4) {
                        Text("正在氣你去 \(state.rival)")
                        Text(timerInterval: since...since.addingTimeInterval(PetAttributes.longestVisit), countsDown: false).monospacedDigit()
                    }
                    .font(.subheadline).foregroundStyle(.secondary)
                }
                HStack {
                    if state.mood == .happy {
                        Button("餵一口") { run { try await PetIsland.feed() } }.buttonStyle(.borderedProminent)
                        Button("戳一下") { run { try await PetIsland.poke() } }.buttonStyle(.bordered)
                    } else {
                        Button("哄哄他") { run { try await PetIsland.comfort() } }.buttonStyle(.borderedProminent)
                        Button("不管他") { run { try await PetIsland.ignore() } }.buttonStyle(.bordered)
                    }
                }
                .tint(Color(red: 0.77, green: 0.42, blue: 0.30))
            }
            .frame(maxWidth: .infinity)
            Toggle("顯示在靈動島", isOn: Binding(get: { onIsland }, set: { on in run { if on { try await PetIsland.show() } else { await PetIsland.hide() } } }))
        } footer: {
            Text("這個開關只管看不看得到，跟生不生氣沒關係。系統一次最多讓它待 8 小時，想要整天都在，看下面的設定教學。")
        }
    }

    private var day: some View {
        Section("今天") {
            LabeledContent("去別家", value: "\(today.visits) 次")
            LabeledContent("總共待了", value: "\(Int(today.seconds / 60)) 分鐘")
            LabeledContent("你們的關係", value: "\(Bond.name(state.hearts))（\(state.hearts) 顆心）")
            if let next = Bond.next(state.hearts) {
                ProgressView(value: Double(state.hearts), total: Double(next)) { Text("再 \(next - state.hearts) 顆心就升級").font(.footnote) }
            }
        }
    }

    private var choices: some View {
        Section {
            Picker("寵物", selection: Binding(get: { state.pet }, set: { new in run { try await PetIsland.change(start: false) { $0.pet = new } } })) {
                ForEach(Pet.allCases) { Text($0.rawValue).tag($0) }
            }
            Picker("天氣", selection: $city) { ForEach(City.allCases) { Text($0.rawValue).tag($0.rawValue) } }
            Toggle("待太久就震動催我", isOn: $nag)
        } header: {
            Text("設定")
        } footer: {
            Text("在別家待到 5、15、30 分鐘時各通知一次。")
        }
    }

    private var lines: some View {
        Section {
            ForEach(ownLines, id: \.self) { Text($0) }
                .onDelete { ownLines.remove(atOffsets: $0); saveLines() }
            HStack {
                TextField("例如：你晚餐自己吃", text: $draft)
                Button("加入") {
                    let line = String(draft.trimmingCharacters(in: .whitespacesAndNewlines).prefix(16))
                    if !line.isEmpty, !ownLines.contains(line) { ownLines.append(line); saveLines() }
                    draft = ""
                }
            }
        } header: {
            Text("自己寫吃醋的話")
        } footer: {
            Text("最多 16 個字。只存在這支手機。")
        }
    }

    private func saveLines() { UserDefaults.standard.set(ownLines, forKey: PetLines.ownKey) }

    private func reload() {
        state = PetIsland.saved
        today = Today.now
        ownLines = UserDefaults.standard.stringArray(forKey: PetLines.ownKey) ?? []
        onIsland = PetIsland.current != nil
    }

    private func askForNotifications() {
        Task { @MainActor in
            let ok = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
            if !ok { nag = false; problem = "請到 設定 › 通知，允許這個 App 傳通知。" }
        }
    }

    private func run(_ work: @escaping @MainActor () async throws -> Void) {
        Task { @MainActor in
            problem = ActivityAuthorizationInfo().areActivitiesEnabled ? "" : "請到 設定 › App › 小籠包上島，打開「即時動態」。"
            do { try await work() } catch { problem = "沒成功：\(error.localizedDescription)" }
            reload()
        }
    }
}

struct SetupView: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        List {
            Section("第一個：打開就吃醋") {
                Text("1. 捷徑 › 自動化 › ＋ › App")
                Text("2. 選 ChatGPT，「已打開」，「立即執行」")
                Text("3. 搜尋「我打開別家 AI 了」，加進去")
                Text("4. 想要震動，再加一個「震動裝置」")
            }
            Section("第二個：離開就停止計時") {
                Text("1. 再按 ＋ › App › ChatGPT")
                Text("2. 改成「已關閉」，「立即執行」")
                Text("3. 搜尋「我回來了」，加進去")
            }
            Section {
                Text("1. 自動化 › ＋ › 特定時間 › 每天，「立即執行」")
                Text("2. 搜尋「把寵物放到靈動島」，加進去")
                Text("3. 做三個：06:00、13:30、21:00")
            } header: {
                Text("第三個：讓它整天都在")
            } footer: {
                Text("平常打開或離開 ChatGPT 的時候，它也會自己續時間。")
            }
            Section {
                Text("點一下：打開 App")
                Text("長按：展開，才看得到按鈕")
                Text("展開後過一下會自己收起來，這是系統規定的。鎖定畫面上會一直是大的。")
            } header: {
                Text("靈動島怎麼用")
            }
            Section {
                Button("打開捷徑") { if let url = URL(string: "shortcuts://") { openURL(url) } }
            } footer: {
                Text("iPhone 不讓 App 自己建立自動化，所以要手動做一次。少了第二個，時間就會一直算。別家 AI 也可以照做，把動作裡的名字改掉就好。")
            }
        }
        .navigationTitle("設定教學")
        .navigationBarTitleDisplayMode(.inline)
    }
}
