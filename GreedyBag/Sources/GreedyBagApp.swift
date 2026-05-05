import SwiftUI
import SwiftData

@main
struct GreedyBagApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: GreedyBagItem.self)
    }
}
