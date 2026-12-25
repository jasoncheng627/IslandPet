import SwiftUI

@main
struct IslandPetApp: App {
    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if CommandLine.arguments.contains("-gallery") { GalleryView(page: 0) }
            else if CommandLine.arguments.contains("-gallery2") { GalleryView(page: 1) }
            else if CommandLine.arguments.contains("-gallery3") { MainPicker(l: .hant, pet: .bun) }
            else { HomeView() }
            #else
            HomeView()
            #endif
        }
    }
}

#if DEBUG
/// Every pet, hat, pose and place. The build takes a picture of each page.
struct GalleryView: View {
    var page: Int

    var body: some View {
        Group { if page == 0 { pets } else { places } }
            .padding(8).frame(maxWidth: .infinity, maxHeight: .infinity).background(Color(white: 0.9))
    }

    private var pets: some View {
        VStack(spacing: 6) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 4) {
                ForEach(Pet.allCases) { PetView(pet: $0, mood: .happy).frame(height: 62) }
                ForEach(Pet.allCases.map { "j" + $0.rawValue }, id: \.self) { PetView(pet: Pet(rawValue: String($0.dropFirst())) ?? .bun, mood: .jealous).frame(height: 62) }
                ForEach(Hat.allCases) { PetView(pet: .bun, mood: .happy, hat: $0).frame(height: 62) }
                ForEach(0..<4, id: \.self) { PetView(pet: [Pet.rabbit, .frog, .ghost, .toast][$0], mood: .sulking, hat: .santa).frame(height: 62) }
            }
            HStack(spacing: 8) { ForEach(Pet.allCases) { PetView(pet: $0, mood: .happy, small: true).frame(width: 20) } }.padding(8).background(.black, in: Capsule())
            HStack(spacing: 30) {
                ForEach([Pose.snack, .bite, .squash, .love], id: \.self) { pose in PetStage(state: .init(pet: .cat, pose: pose, snack: "🍓"), size: 52) }
            }
            .padding(.top, 20)
        }
    }

    private var places: some View {
        VStack(spacing: 6) {
            island(.init(pet: .bun, backdrop: .room, mood: .jealous, line: "你去，我不難過（假的）", awaySince: .now.addingTimeInterval(-754), rival: "DeepSeek", hearts: 16, city: "台北", temperature: "15°", sky: .rain))
            island(.init(pet: .penguin, hat: .santa, backdrop: .snow, lang: .en, line: "It's fine. I'm used to it", hearts: 128, city: "Reykjavík", temperature: "-3°", sky: .snow))
            island(.init(pet: .bun, hat: .party, backdrop: .party, line: "好吃！再一口", hearts: 11, city: "台北", temperature: "13°", sky: .rain))
            island(.init(pet: .boba, hat: .shades, backdrop: .beach, pose: .love, lang: .hans, line: Lang.hans("全糖的喜歡你", ""), hearts: 42, city: "東京", temperature: "24°"))
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                ForEach(Backdrop.allCases.filter { $0 != .auto }) { place in
                    ZStack { BackdropView(place: place); PetView(pet: .rabbit, mood: .happy).frame(width: 40).offset(x: -4, y: 4) }.frame(height: 48).clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private func island(_ state: PetAttributes.ContentState) -> some View {
        SceneView(state: state).padding(.horizontal, 18).padding(.vertical, 12).frame(width: 371).background(.black, in: RoundedRectangle(cornerRadius: 40))
    }
}
#endif
