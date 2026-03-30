import Foundation

extension Date {
    var relativeDescription: String {
        let diff = Date().timeIntervalSince(self)
        switch diff {
        case ..<60:         return "just now"
        case ..<3600:       return "\(Int(diff / 60))m ago"
        case ..<86400:      return "\(Int(diff / 3600))h ago"
        case ..<172800:     return "yesterday"
        default:            return "\(Int(diff / 86400))d ago"
        }
    }
}
