import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            BuildView()
                .tabItem {
                    Label("Build", systemImage: "bolt.fill")
                }

            ProjectsView()
                .tabItem {
                    Label("Projects", systemImage: "folder.fill")
                }

            ExploreView()
                .tabItem {
                    Label("Explore", systemImage: "safari.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(Color.accent)
    }
}

#Preview {
    ContentView()
        .environmentObject(ProjectStore())
        .environmentObject(AppSettings())
}
