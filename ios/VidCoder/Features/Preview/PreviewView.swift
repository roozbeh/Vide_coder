import SwiftUI

enum PreviewTab: String, CaseIterable {
    case preview = "Preview"
    case code    = "Code"
    case chat    = "Chat"

    var icon: String {
        switch self {
        case .preview: return "iphone"
        case .code:    return "chevron.left.forwardslash.chevron.right"
        case .chat:    return "bubble.left.and.bubble.right"
        }
    }
}

struct PreviewView: View {
    @Binding var project: Project
    @EnvironmentObject private var store: ProjectStore

    @State private var activeTab: PreviewTab = .preview
    @State private var isIterating = false
    @State private var iterationError: String? = nil

    var body: some View {
        VStack(spacing: 0) {
            // Tab picker
            tabBar

            // Content
            switch activeTab {
            case .preview: previewTab
            case .code:    codeTab
            case .chat:    chatTab
            }
        }
        .background(Color.background)
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
        .toolbarBackground(Color.cardBg, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: project.code, subject: Text(project.name), message: Text("Built with VidCoder")) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .alert("Update Failed", isPresented: Binding(get: { iterationError != nil }, set: { if !$0 { iterationError = nil } })) {
            Button("OK") {}
        } message: {
            Text(iterationError ?? "")
        }
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(PreviewTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) { activeTab = tab }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 15, weight: .medium))
                        Text(tab.rawValue)
                            .font(.caption).fontWeight(.semibold)
                    }
                    .foregroundStyle(activeTab == tab ? Color.accent : Color.textMuted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .overlay(alignment: .bottom) {
                        if activeTab == tab {
                            Rectangle()
                                .fill(Color.accent)
                                .frame(height: 2)
                        }
                    }
                }
            }
        }
        .background(Color.cardBg)
        .overlay(alignment: .bottom) {
            Divider().background(Color.border)
        }
    }

    // MARK: - Preview Tab

    private var previewTab: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Phone mockup
                ZStack {
                    RoundedRectangle(cornerRadius: 40)
                        .strokeBorder(Color.border, lineWidth: 2)
                        .frame(width: 220, height: 420)
                        .background(
                            RoundedRectangle(cornerRadius: 40)
                                .fill(Color.cardBg)
                        )

                    VStack(spacing: 12) {
                        Image(systemName: "iphone")
                            .font(.system(size: 48))
                            .foregroundStyle(Color.textMuted)
                        Text("Open in Expo Snack")
                            .font(.subheadline).fontWeight(.semibold)
                            .foregroundStyle(Color.textPrimary)
                        Text("Tap below to preview\nyour app in browser")
                            .font(.caption)
                            .foregroundStyle(Color.textMuted)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 32)

                // Open in browser — Apple Rule 2.5.2 compliant approach
                if let url = expoSnackURL {
                    Link(destination: url) {
                        Label("Open Live Preview", systemImage: "safari")
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.accent)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal)
                }

                infoCards
            }
            .padding(.bottom, 40)
        }
        .background(Color.background)
    }

    private var expoSnackURL: URL? {
        guard !project.code.isEmpty else { return nil }
        // Encode code into Expo Snack URL (opens in Safari, not in-app WebView)
        let encoded = project.code.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "https://snack.expo.dev/?code=\(encoded.prefix(2000))")
    }

    private var infoCards: some View {
        VStack(spacing: 12) {
            InfoCard(icon: "checkmark.shield.fill", color: .success, title: "Apple Compliant", body: "Preview opens in browser — no in-app code execution (Rule 2.5.2 safe).")
            InfoCard(icon: "arrow.down.circle.fill", color: .accentLight, title: "Download Source", body: "Switch to the Code tab to copy your full Swift source code.")
        }
        .padding(.horizontal)
    }

    // MARK: - Code Tab

    private var codeTab: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack {
                Label("App.swift", systemImage: "doc.text")
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(Color.textMuted)
                Spacer()
                Button {
                    UIPasteboard.general.string = project.code
                } label: {
                    Label("Copy", systemImage: "doc.on.doc")
                        .font(.caption).fontWeight(.semibold)
                        .foregroundStyle(Color.accent)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.cardBg)
            .overlay(alignment: .bottom) { Divider().background(Color.border) }

            ScrollView([.horizontal, .vertical]) {
                Text(project.code.isEmpty ? "// No code generated yet" : project.code)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(Color(hex: "#A9B1D6"))
                    .textSelection(.enabled)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color(hex: "#0D0D14"))
        }
    }

    // MARK: - Chat Tab

    private var chatTab: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        systemMessage("App generated! Describe what you want to change and I'll update it.")

                        ForEach(project.chat) { msg in
                            ChatBubble(message: msg)
                                .id(msg.id)
                        }

                        if isIterating {
                            HStack(spacing: 8) {
                                ProgressView().tint(Color.accent)
                                Text("Updating app…")
                                    .font(.caption)
                                    .foregroundStyle(Color.textMuted)
                            }
                            .padding(12)
                        }
                    }
                    .padding(16)
                }
                .onChange(of: project.chat.count) { _ in
                    if let last = project.chat.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }

            ChatInputBar(isDisabled: isIterating) { message in
                Task { await iterate(message: message) }
            }
        }
        .background(Color.background)
    }

    private func systemMessage(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(Color.textMuted)
            .padding(12)
            .background(Color.cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.border, lineWidth: 1))
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Iteration

    @MainActor
    private func iterate(message: String) async {
        guard !isIterating else { return }
        isIterating = true
        defer { isIterating = false }

        let userMsg = ChatMessage(role: .user, content: message)
        project.chat.append(userMsg)
        store.update(project)

        do {
            let updatedCode = try await APIService.shared.iterateApp(currentCode: project.code, message: message)
            project.code = updatedCode
            project.updatedAt = Date()
            let assistantMsg = ChatMessage(role: .assistant, content: "Updated! Check the Preview and Code tabs.")
            project.chat.append(assistantMsg)
            store.update(project)
        } catch {
            let errMsg = ChatMessage(role: .assistant, content: "Failed to update: \(error.localizedDescription)")
            project.chat.append(errMsg)
            store.update(project)
            iterationError = error.localizedDescription
        }
    }
}

// MARK: - Supporting Views

private struct InfoCard: View {
    let icon: String
    let color: Color
    let title: String
    let body: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline).fontWeight(.semibold).foregroundStyle(Color.textPrimary)
                Text(body).font(.caption).foregroundStyle(Color.textMuted).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .background(Color.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.border, lineWidth: 1))
    }
}

private struct ChatBubble: View {
    let message: ChatMessage

    var body: some View {
        Text(message.content)
            .font(.subheadline)
            .foregroundStyle(message.role == .user ? .white : Color.textPrimary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(message.role == .user ? Color.accent : Color.cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                message.role == .assistant
                    ? RoundedRectangle(cornerRadius: 16).stroke(Color.border, lineWidth: 1)
                    : nil
            )
            .frame(maxWidth: .infinity, alignment: message.role == .user ? .trailing : .leading)
    }
}

private struct ChatInputBar: View {
    let isDisabled: Bool
    let onSend: (String) -> Void

    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField("Describe a change…", text: $text, axis: .vertical)
                .focused($focused)
                .lineLimit(1...5)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.border, lineWidth: 1))
                .foregroundStyle(Color.textPrimary)
                .disabled(isDisabled)

            Button {
                let msg = text.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !msg.isEmpty else { return }
                text = ""
                onSend(msg)
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(text.trimmingCharacters(in: .whitespaces).isEmpty || isDisabled ? Color.accent.opacity(0.4) : Color.accent)
            }
            .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty || isDisabled)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.background)
        .overlay(alignment: .top) {
            Divider().background(Color.border)
        }
    }
}

#Preview {
    NavigationStack {
        PreviewView(project: .constant(Project(
            name: "My App",
            prompt: "A habit tracker",
            code: "import SwiftUI\n\nstruct ContentView: View {\n    var body: some View {\n        Text(\"Hello!\")\n    }\n}",
            status: .ready
        )))
        .environmentObject(ProjectStore())
    }
}
