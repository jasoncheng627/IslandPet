import ActivityKit
import SwiftUI

struct HomeView: View {
    @AppStorage(PetIsland.cityKey) private var city = City.taipei.rawValue
    @State private var state = PetAttributes.ContentState()
    @State private var onIsland = false
    @State private var problem = ""
    @Environment(\.scenePhase) private var phase

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 6) {
                        BunView(mood: state.mood).frame(height: 170)
                        Text(state.line).font(.headline)
                        Text("被哄了 \(state.hearts) 次").font(.subheadline).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    Button(onIsland ? "下島" : "上島") {
                        run {
                            if onIsland { await PetIsland.stop() } else { _ = try await StartPetIntent().perform() }
                        }
                    }
                    .font(.headline).frame(maxWidth: .infinity)
                }
                if !problem.isEmpty {
                    Section { Text(problem).foregroundStyle(.red) }
                }
                Section("試試看") {
                    Button("假裝打開 ChatGPT") { run { _ = try await AwayIntent().perform() } }
                    Button("假裝回來了") { run { _ = try await BackIntent().perform() } }
                }
                Section("天氣") {
                    Picker("城市", selection: $city) {
                        ForEach(City.allCases) { Text($0.rawValue).tag($0.rawValue) }
                    }
                }
                Section("讓它自己吃醋") {
                    Text("1. 打開「捷徑」› 自動化 › + › App")
                    Text("2. 選 ChatGPT，勾「已打開」，選「立即執行」")
                    Text("3. 動作選「我打開別家 AI 了」")
                    Text("4. 再做一個，勾「已關閉」，動作選「我回來了」")
                }
                .font(.subheadline)
            }
            .navigationTitle("小籠包上島")
        }
        .task { reload() }
        .onChange(of: phase) { if phase == .active { reload() } }
        .onChange(of: city) { run { await PetIsland.refreshWeather() } }
    }

    private func reload() {
        state = PetIsland.current?.content.state ?? PetIsland.saved
        onIsland = PetIsland.current != nil
    }

    private func run(_ work: @escaping @MainActor () async throws -> Void) {
        Task { @MainActor in
            problem = ActivityAuthorizationInfo().areActivitiesEnabled ? "" : "請到 設定 › 小籠包上島，打開「即時動態」。"
            do { try await work() } catch { problem = "沒成功：\(error.localizedDescription)" }
            reload()
        }
    }
}
