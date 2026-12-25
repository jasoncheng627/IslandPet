import SwiftUI

@main
struct IslandPetApp: App {
    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if CommandLine.arguments.contains("-gallery") { GalleryView() } else { HomeView() }
            #else
            HomeView()
            #endif
        }
    }
}

#if DEBUG
/// Every pet in every mood, and the opened island. The build takes a picture of it.
struct GalleryView: View {
    private func state(_ pet: Pet, _ mood: Mood, _ line: String, away: Bool = false, hearts: Int = 16) -> PetAttributes.ContentState {
        .init(pet: pet, mood: mood, line: line, awaySince: away ? .now.addingTimeInterval(-754) : nil, rival: "ChatGPT", hearts: hearts, weather: "15° 雨", night: false)
    }

    var body: some View {
        VStack(spacing: 10) {
            ForEach(Mood.allCases, id: \.self) { mood in
                HStack { ForEach(Pet.allCases) { PetView(pet: $0, mood: mood).frame(height: 74) } }
            }
            HStack(spacing: 14) { ForEach(Pet.allCases) { PetView(pet: $0, mood: .jealous, small: true).frame(width: 25) } }.padding(8).background(.black, in: Capsule())
            island(state(.bun, .jealous, "你去，我不難過（假的）", away: true))
            island(state(.cat, .happy, "去喝水，不要戳我"))
            island(state(.half, .sulking, "我去角落待著", away: true))
        }
        .padding(8).frame(maxWidth: .infinity, maxHeight: .infinity).background(Color(white: 0.9))
    }

    private func island(_ state: PetAttributes.ContentState) -> some View {
        SceneView(state: state).padding(.horizontal, 20).padding(.vertical, 14).frame(width: 371).background(.black, in: RoundedRectangle(cornerRadius: 42))
    }
}
#endif
