import SwiftUI

struct ProjectsView: View {
    @EnvironmentObject private var store: ProjectStore

    var body: some View {
        NavigationStack {
            Group {
                if store.projects.isEmpty {
                    emptyState
                } else {
                    projectList
                }
            }
            .navigationTitle("My Projects")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.background)
            .toolbarBackground(Color.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 60))
                .foregroundStyle(Color.textMuted)
            Text("No projects yet")
                .font(.title2).fontWeight(.bold)
                .foregroundStyle(Color.textPrimary)
            Text("Go to Build and describe your first app idea")
                .font(.subheadline)
                .foregroundStyle(Color.textMuted)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
    }

    // MARK: - Project List

    private var projectList: some View {
        List {
            ForEach(store.projects) { project in
                NavigationLink(destination: projectDestination(project)) {
                    ProjectRow(project: project)
                }
                .listRowBackground(Color.cardBg)
                .listRowSeparatorTint(Color.border)
            }
            .onDelete { offsets in
                offsets.forEach { store.delete(store.projects[$0]) }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.background)
    }

    @ViewBuilder
    private func projectDestination(_ project: Project) -> some View {
        if let idx = store.projects.firstIndex(where: { $0.id == project.id }) {
            PreviewView(project: Binding(
                get: { store.projects[idx] },
                set: { store.update($0) }
            ))
        }
    }
}

// MARK: - ProjectRow

struct ProjectRow: View {
    let project: Project

    var statusColor: Color {
        switch project.status {
        case .ready:      return Color.success
        case .generating: return Color.accentLight
        case .error:      return Color.danger
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.accent.opacity(0.15))
                    .frame(width: 48, height: 48)
                Text(String(project.name.prefix(1)).uppercased())
                    .font(.title2).fontWeight(.bold)
                    .foregroundStyle(Color.accent)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(project.name)
                    .font(.subheadline).fontWeight(.semibold)
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 6, height: 6)
                    Text("\(project.status.rawValue) · \(project.updatedAt.relativeDescription)")
                        .font(.caption)
                        .foregroundStyle(Color.textMuted)
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ProjectsView()
        .environmentObject(ProjectStore())
}
