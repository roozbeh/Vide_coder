import SwiftUI

@main
struct VidCoderApp: App {
    @StateObject private var projectStore = ProjectStore()
    @StateObject private var settings = AppSettings()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(projectStore)
                .environmentObject(settings)
                .preferredColorScheme(.dark)
        }
    }
}
