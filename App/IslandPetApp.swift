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
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 4) {
                ForEach(Pet.allCases) { PetView(pet: $0, mood: .happy).frame(height: 62) }
                ForEach(Pet.allCases.map { "j" + $0.rawValue }, id: \.self) { PetView(pet: Pet(rawValue: String($0.dropFirst())) ?? .bun, mood: .jealous).frame(height: 62) }
                ForEach(Hat.allCases) { PetView(pet: .bun, mood: .happy, hat: $0).frame(height: 62) }
                ForEach(0..<4, id: \.self) { PetView(pet: [Pet.rabbit, .frog, .ghost, .toast][$0], mood: .sulking, hat: .santa).frame(height: 62) }
            }
            HStack(spacing: 2) { ForEach(Pet.allCases) { PetView(pet: $0, mood: .happy, small: true).frame(width: 18) } }.padding(8).background(.black, in: Capsule())
            HStack(spacing: 30) {
                ForEach([Pose.snack, .bite, .squash, .love], id: \.self) { pose in PetStage(state: .init(pet: .whale, pose: pose, snack: "🍚"), size: 52) }
            }
            .padding(.top, 20)
        }
    }

    private var places: some View {
        VStack(spacing: 6) {
            island(.init(pet: .claudia, backdrop: .cafe, mood: .jealous, line: "哼，我把書闔上了", awaySince: .now.addingTimeInterval(-754), rival: "Gemini", hearts: 16, city: "台北", temperature: "13°", sky: .rain))
            island(.init(pet: .whale, backdrop: .beach, pose: .love, line: "是我的最愛！", hearts: 32, city: "台北", temperature: "24°"))
            island(.init(pet: .dragon, backdrop: .night, lang: .en, line: "I'm ancient. Ask.", hearts: 128, city: "Melbourne", temperature: "18°", night: true))
            island(.init(pet: .imp, backdrop: .party, mood: .sulking, lang: .hans, line: Lang.hans("好，我記住了", ""), hearts: 7, city: "台北", temperature: "13°", sky: .rain))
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
