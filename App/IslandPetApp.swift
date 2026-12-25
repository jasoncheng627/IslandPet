import SwiftUI

@main
struct IslandPetApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
            #if DEBUG
                .task { await Demo.runIfAsked() }
            #endif
        }
    }
}

#if DEBUG
/// For the pictures that the build takes in a simulator: goes on the island, then gets jealous while another app is open.
@MainActor
enum Demo {
    static func runIfAsked() async {
        guard CommandLine.arguments.contains("-demo") else { return }
        let task = UIApplication.shared.beginBackgroundTask()
        _ = try? await StartPetIntent().perform()
        try? await Task.sleep(for: .seconds(14))
        _ = try? await AwayIntent().perform()
        try? await Task.sleep(for: .seconds(10))
        UIApplication.shared.endBackgroundTask(task)
    }
}
#endif
