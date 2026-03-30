import SwiftUI

struct CommunityApp: Identifiable {
    let id: String
    let name: String
    let emoji: String
    let description: String
    let author: String
    let likes: Int
    let prompt: String
}

struct ExploreView: View {
    @EnvironmentObject private var store: ProjectStore
    @State private var sortBy: SortOption = .trending
    @State private var remixPrompt: String? = nil
    @State private var showBuildSheet = false

    enum SortOption: String, CaseIterable {
        case trending = "Trending"
        case newest   = "Newest"
    }

    private let apps: [CommunityApp] = [
        CommunityApp(id: "1", name: "HabitFlow", emoji: "🌊", description: "Daily habits with animated streak rings and progress charts.", author: "alex_dev", likes: 248, prompt: "Build a daily habit tracker iOS app with animated streak rings and weekly progress charts. Dark theme with purple accents."),
        CommunityApp(id: "2", name: "SplitEasy", emoji: "🧾", description: "Split bills among friends with real-time balance tracking.", author: "priya_m", likes: 192, prompt: "Build a bill splitting iOS app with real-time balance tracking among friends. Support unequal splits."),
        CommunityApp(id: "3", name: "WordBlitz", emoji: "🔤", description: "Fast-paced Wordle-style word game with daily challenges.", author: "game_maker", likes: 341, prompt: "Build a Wordle-style word guessing iOS app with daily challenges and a streak counter."),
        CommunityApp(id: "4", name: "MoodMap", emoji: "😊", description: "Log daily mood and visualize emotional patterns over time.", author: "wellness_dev", likes: 178, prompt: "Build a mood journaling iOS app with calendar heatmap visualization of emotional patterns."),
        CommunityApp(id: "5", name: "FocusZen", emoji: "🍅", description: "Pomodoro timer with ambient sounds and session analytics.", author: "productivity_h", likes: 215, prompt: "Build a Pomodoro timer iOS app with ambient sounds and focus session analytics."),
        CommunityApp(id: "6", name: "CashLens", emoji: "💸", description: "Smart expense tracker with automatic categorization.", author: "fintech_sam", likes: 129, prompt: "Build an expense tracker iOS app with automatic categorization and monthly budget charts."),
    ]

    var sorted: [CommunityApp] {
        switch sortBy {
        case .trending: return apps.sorted { $0.likes > $1.likes }
        case .newest:   return apps // already newest-first in source
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(sorted) { app in
                        CommunityCard(app: app) {
                            remixPrompt = app.prompt
                            showBuildSheet = true
                        }
                    }
                }
                .padding()
            }
            .background(Color.background)
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort", selection: $sortBy) {
                            ForEach(SortOption.allCases, id: \.self) {
                                Text($0.rawValue).tag($0)
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                    }
                }
            }
            .sheet(isPresented: $showBuildSheet) {
                if let p = remixPrompt {
                    RemixSheet(prompt: p)
                        .environmentObject(store)
                }
            }
        }
    }
}

// MARK: - CommunityCard

private struct CommunityCard: View {
    let app: CommunityApp
    let onRemix: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Preview banner
            ZStack {
                Rectangle()
                    .fill(Color.cardBg)
                    .frame(height: 100)
                Text(app.emoji)
                    .font(.system(size: 52))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(app.name)
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)

                Text(app.description)
                    .font(.subheadline)
                    .foregroundStyle(Color.textMuted)
                    .lineLimit(2)

                HStack {
                    Label(app.author, systemImage: "person.circle")
                        .font(.caption)
                        .foregroundStyle(Color.textMuted)
                    Spacer()
                    Label("\(app.likes)", systemImage: "heart.fill")
                        .font(.caption)
                        .foregroundStyle(Color.danger)

                    Button("Remix", action: onRemix)
                        .font(.caption).fontWeight(.bold)
                        .foregroundStyle(Color.accent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.accent.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(14)
        }
        .background(Color.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.border, lineWidth: 1))
    }
}

// MARK: - RemixSheet

private struct RemixSheet: View {
    let prompt: String
    @EnvironmentObject private var store: ProjectStore
    @Environment(\.dismiss) private var dismiss
    @State private var editedPrompt: String
    @State private var isGenerating = false
    @State private var error: String? = nil

    init(prompt: String) {
        self.prompt = prompt
        self._editedPrompt = State(initialValue: prompt)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Customize the prompt before building:")
                    .font(.subheadline)
                    .foregroundStyle(Color.textMuted)
                    .padding(.horizontal)

                TextEditor(text: $editedPrompt)
                    .scrollContentBackground(.hidden)
                    .foregroundStyle(Color.textPrimary)
                    .padding(12)
                    .background(Color.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.border, lineWidth: 1))
                    .frame(minHeight: 160)
                    .padding(.horizontal)

                Spacer()
            }
            .padding(.top)
            .background(Color.background)
            .navigationTitle("Remix App")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.cardBg, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.textMuted)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await buildRemix() }
                    } label: {
                        if isGenerating {
                            ProgressView().tint(Color.accent)
                        } else {
                            Text("Build")
                                .fontWeight(.bold)
                                .foregroundStyle(Color.accent)
                        }
                    }
                    .disabled(isGenerating)
                }
            }
        }
        .alert("Error", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK") {}
        } message: {
            Text(error ?? "")
        }
    }

    @MainActor
    private func buildRemix() async {
        isGenerating = true
        defer { isGenerating = false }

        var project = Project(name: "Remix", prompt: editedPrompt)
        store.add(project)

        do {
            let code = try await APIService.shared.generateApp(prompt: editedPrompt)
            project.code = code
            project.status = .ready
            store.update(project)
            dismiss()
        } catch {
            project.status = .error
            store.update(project)
            self.error = error.localizedDescription
        }
    }
}

#Preview {
    ExploreView()
        .environmentObject(ProjectStore())
}
