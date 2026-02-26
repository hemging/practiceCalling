import SwiftUI
import SwiftData

@main
struct PracticeCallingApp: App {

    @StateObject private var navPath = NavigationPathHolder()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $navPath.path) {
                HomeView()
            }
            .environmentObject(navPath)
        }
        .modelContainer(for: PracticeRecord.self)
    }
}
