import Foundation

public enum ExpandedLineLimit: String, CaseIterable, Sendable {
    case lines1000 = "1000"
    case lines5000 = "5000"
    case unlimited

    public var maxLines: Int {
        switch self {
        case .lines1000: 1000
        case .lines5000: 5000
        case .unlimited: Int.max
        }
    }
}
