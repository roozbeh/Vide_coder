import Foundation
import Combine

// MARK: - ProjectStore

final class ProjectStore: ObservableObject {
    @Published private(set) var projects: [Project] = []

    private let saveURL: URL = {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("projects.json")
    }()

    init() {
        load()
    }

    // MARK: - CRUD

    func add(_ project: Project) {
        projects.insert(project, at: 0)
        save()
    }

    func update(_ project: Project) {
        guard let idx = projects.firstIndex(where: { $0.id == project.id }) else { return }
        projects[idx] = project
        save()
    }

    func delete(_ project: Project) {
        projects.removeAll { $0.id == project.id }
        save()
    }

    func deleteAll() {
        projects.removeAll()
        save()
    }

    // MARK: - Persistence

    private func save() {
        do {
            let data = try JSONEncoder().encode(projects)
            try data.write(to: saveURL, options: .atomicWrite)
        } catch {
            print("[ProjectStore] Save failed: \(error)")
        }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: saveURL.path) else { return }
        do {
            let data = try Data(contentsOf: saveURL)
            projects = try JSONDecoder().decode([Project].self, from: data)
        } catch {
            print("[ProjectStore] Load failed: \(error)")
        }
    }
}
