import Foundation
import Combine

final class AppSettings: ObservableObject {
    @Published var apiBaseURL: String {
        didSet { UserDefaults.standard.set(apiBaseURL, forKey: "apiBaseURL") }
    }
    @Published var securityScanEnabled: Bool {
        didSet { UserDefaults.standard.set(securityScanEnabled, forKey: "securityScanEnabled") }
    }
    @Published var iterativeModeEnabled: Bool {
        didSet { UserDefaults.standard.set(iterativeModeEnabled, forKey: "iterativeModeEnabled") }
    }

    init() {
        self.apiBaseURL = UserDefaults.standard.string(forKey: "apiBaseURL") ?? "http://localhost:3000"
        self.securityScanEnabled = UserDefaults.standard.bool(forKey: "securityScanEnabled")
        self.iterativeModeEnabled = UserDefaults.standard.object(forKey: "iterativeModeEnabled") as? Bool ?? true
    }
}
