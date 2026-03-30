import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: ProjectStore
    @State private var showDeleteAlert = false
    @State private var editingAPIURL = false
    @State private var tempURL = ""

    var body: some View {
        NavigationStack {
            Form {
                // API
                Section {
                    HStack {
                        Label("Backend URL", systemImage: "server.rack")
                            .foregroundStyle(Color.textPrimary)
                        Spacer()
                        Text(settings.apiBaseURL)
                            .font(.caption)
                            .foregroundStyle(Color.textMuted)
                            .lineLimit(1)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        tempURL = settings.apiBaseURL
                        editingAPIURL = true
                    }
                } header: {
                    Text("Server")
                }

                // AI Features
                Section {
                    Toggle(isOn: $settings.securityScanEnabled) {
                        Label("Security Scan Before Export", systemImage: "shield.checkered")
                            .foregroundStyle(Color.textPrimary)
                    }
                    .tint(Color.accent)

                    Toggle(isOn: $settings.iterativeModeEnabled) {
                        Label("Iterative Chat Mode", systemImage: "bubble.left.and.bubble.right")
                            .foregroundStyle(Color.textPrimary)
                    }
                    .tint(Color.accent)
                } header: {
                    Text("AI Features")
                }

                // Usage
                Section {
                    HStack {
                        Label("Projects", systemImage: "folder")
                            .foregroundStyle(Color.textPrimary)
                        Spacer()
                        Text("\(store.projects.count)")
                            .foregroundStyle(Color.textMuted)
                    }
                } header: {
                    Text("Usage")
                }

                // About
                Section {
                    HStack {
                        Label("Version", systemImage: "info.circle")
                            .foregroundStyle(Color.textPrimary)
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(Color.textMuted)
                    }
                    Link(destination: URL(string: "https://github.com/roozbeh/vide_coder")!) {
                        Label("Source on GitHub", systemImage: "chevron.left.forwardslash.chevron.right")
                            .foregroundStyle(Color.accent)
                    }
                } header: {
                    Text("About")
                }

                // Danger zone
                Section {
                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        Label("Delete All Projects", systemImage: "trash")
                    }
                } header: {
                    Text("Danger Zone")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("Delete All Projects?", isPresented: $showDeleteAlert) {
                Button("Delete All", role: .destructive) { store.deleteAll() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This cannot be undone.")
            }
            .alert("Backend URL", isPresented: $editingAPIURL) {
                TextField("http://localhost:3000", text: $tempURL)
                    .keyboardType(.URL)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                Button("Save") {
                    let trimmed = tempURL.trimmingCharacters(in: .whitespaces)
                    if !trimmed.isEmpty { settings.apiBaseURL = trimmed }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Enter the URL of your VidCoder backend server.")
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppSettings())
        .environmentObject(ProjectStore())
}
