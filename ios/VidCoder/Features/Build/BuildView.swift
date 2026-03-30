import SwiftUI

struct BuildView: View {
    @EnvironmentObject private var store: ProjectStore
    @State private var prompt = ""
    @State private var selectedCategory: String? = nil
    @State private var isGenerating = false
    @State private var error: String? = nil
    @State private var generatedProject: Project? = nil
    @FocusState private var promptFocused: Bool

    private let categories = IdeaTemplates.categories

    var filteredTemplates: [AppTemplate] {
        if let cat = selectedCategory {
            return IdeaTemplates.all.filter { $0.category == cat }
        }
        return Array(IdeaTemplates.all.prefix(6))
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        headerSection
                        promptSection
                        templatesSection
                        Spacer(minLength: 40)
                    }
                }
                .background(Color.background)
                .scrollDismissesKeyboard(.interactively)

                if let project = generatedProject {
                    NavigationLink(
                        destination: PreviewView(project: binding(for: project)),
                        isActive: Binding(
                            get: { generatedProject != nil },
                            set: { if !$0 { generatedProject = nil } }
                        )
                    ) { EmptyView() }
                }
            }
            .navigationBarHidden(true)
        }
        .alert("Generation Failed", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK") { error = nil }
        } message: {
            Text(error ?? "")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("VidCoder")
                .font(.system(size: 34, weight: .black))
                .foregroundStyle(Color.textPrimary)
            Text("Describe your app. We'll build it.")
                .font(.subheadline)
                .foregroundStyle(Color.textMuted)
        }
        .padding(.horizontal)
        .padding(.top, 60)
    }

    // MARK: - Prompt Input

    private var promptSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                TextEditor(text: $prompt)
                    .focused($promptFocused)
                    .scrollContentBackground(.hidden)
                    .foregroundStyle(Color.textPrimary)
                    .font(.body)
                    .frame(minHeight: 100, maxHeight: 180)
                    .padding(.horizontal, 12)
                    .padding(.top, 12)
                    .overlay(alignment: .topLeading) {
                        if prompt.isEmpty {
                            Text("Describe the app you want to build...")
                                .foregroundStyle(Color.textMuted)
                                .font(.body)
                                .padding(.horizontal, 16)
                                .padding(.top, 20)
                                .allowsHitTesting(false)
                        }
                    }

                Divider()
                    .background(Color.border)

                HStack {
                    Text("\(prompt.count)/1000")
                        .font(.caption)
                        .foregroundStyle(Color.textMuted)

                    Spacer()

                    Button {
                        Task { await generate() }
                    } label: {
                        HStack(spacing: 6) {
                            if isGenerating {
                                ProgressView()
                                    .tint(.white)
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "bolt.fill")
                            }
                            Text(isGenerating ? "Building…" : "Build App")
                                .fontWeight(.bold)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(prompt.trimmingCharacters(in: .whitespaces).isEmpty || isGenerating ? Color.accent.opacity(0.4) : Color.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(prompt.trimmingCharacters(in: .whitespaces).isEmpty || isGenerating)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
            }
            .background(Color.cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.border, lineWidth: 1))
        }
        .padding(.horizontal)
    }

    // MARK: - Templates

    private var templatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Need inspiration?")
                .font(.headline)
                .foregroundStyle(Color.textPrimary)
                .padding(.horizontal)

            // Category chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(categories, id: \.self) { cat in
                        Button {
                            selectedCategory = selectedCategory == cat ? nil : cat
                        } label: {
                            Text(cat)
                                .font(.subheadline).fontWeight(.semibold)
                                .foregroundStyle(selectedCategory == cat ? .white : Color.textMuted)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(selectedCategory == cat ? Color.accent : Color.cardBg)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(selectedCategory == cat ? Color.accent : Color.border, lineWidth: 1))
                        }
                    }
                }
                .padding(.horizontal)
            }

            // Template cards
            LazyVStack(spacing: 12) {
                ForEach(filteredTemplates) { template in
                    Button {
                        prompt = template.prompt
                        promptFocused = false
                    } label: {
                        TemplateCard(template: template)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
        }
    }

    // MARK: - Actions

    @MainActor
    private func generate() async {
        let trimmed = prompt.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        promptFocused = false
        isGenerating = true
        defer { isGenerating = false }

        let name = String(trimmed.split(separator: " ").prefix(4).joined(separator: " ").prefix(1).uppercased()
            + trimmed.split(separator: " ").prefix(4).joined(separator: " ").dropFirst())

        var project = Project(name: name, prompt: trimmed)
        store.add(project)

        do {
            let code = try await APIService.shared.generateApp(prompt: trimmed)
            project.code = code
            project.status = .ready
            project.updatedAt = Date()
            store.update(project)
            generatedProject = project
        } catch {
            project.status = .error
            store.update(project)
            self.error = error.localizedDescription
        }
    }

    private func binding(for project: Project) -> Binding<Project> {
        guard let idx = store.projects.firstIndex(where: { $0.id == project.id }) else {
            fatalError("Project not found in store")
        }
        return Binding(
            get: { self.store.projects[idx] },
            set: { self.store.update($0) }
        )
    }
}

// MARK: - TemplateCard

private struct TemplateCard: View {
    let template: AppTemplate

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Text(template.emoji)
                .font(.largeTitle)

            VStack(alignment: .leading, spacing: 4) {
                Text(template.title)
                    .font(.subheadline).fontWeight(.bold)
                    .foregroundStyle(Color.textPrimary)
                Text(template.description)
                    .font(.caption)
                    .foregroundStyle(Color.textMuted)
                    .lineLimit(2)
            }

            Spacer()

            Image(systemName: "arrow.up.left.square")
                .foregroundStyle(Color.accent)
                .font(.title3)
        }
        .padding(16)
        .background(Color.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.border, lineWidth: 1))
    }
}

#Preview {
    BuildView()
        .environmentObject(ProjectStore())
        .environmentObject(AppSettings())
}
