import SwiftUI
import SwiftData

@main
struct RepApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [LoggedSet.self, WorkoutSession.self], isAutosaveEnabled: true)
    }
}
